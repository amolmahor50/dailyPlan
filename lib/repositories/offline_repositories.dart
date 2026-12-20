import 'dart:async';
import 'dart:convert';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/utils/decimal_utils.dart';
import '../data/local/local_database.dart';
import '../models/app_settings.dart';
import '../models/borrowing_record.dart';
import '../models/lending_record.dart';
import '../models/person.dart';
import '../models/repayment_record.dart';
import '../models/split_expense.dart';
import 'offline_sync_service.dart';
import 'repository_interfaces.dart';

T _enumByName<T extends Enum>(List<T> values, Object? raw, T fallback) {
  final name = raw?.toString();
  if (name == null || name.isEmpty) return fallback;
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

Decimal _toDecimal(Object? value) {
  if (value == null) return Decimal.zero;
  return Decimal.parse(value.toString());
}

DateTime _toDateTime(Object? value) {
  if (value == null) return DateTime.now();
  if (value is DateTime) return value;
  return DateTime.parse(value.toString()).toLocal();
}

DateTime? _toNullableDateTime(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  final str = value.toString().trim();
  if (str.isEmpty) return null;
  return DateTime.parse(str).toLocal();
}

abstract class _BaseOfflineRepository {
  _BaseOfflineRepository(this._client, this._localDb, this._sync);

  final SupabaseClient _client;
  final LocalDatabase _localDb;
  final OfflineSyncService _sync;

  String? get _userId => _client.auth.currentUser?.id;

  String _requireUserId() {
    final uid = _userId;
    if (uid == null) {
      throw StateError('No authenticated user.');
    }
    return uid;
  }

  /// Triggers a non-blocking background sync from Supabase into SQLite.
  void _scheduleBackgroundPull({
    required String table,
    required Map<String, dynamic> Function(Map<String, dynamic> remote)
    toLocalRow,
  }) {
    if (!_sync.shouldPullTable(table)) return;
    _sync.markPulled(table);
    unawaited(_pullFromRemoteIfOnline(table: table, toLocalRow: toLocalRow));
  }

  /// Syncs pending local writes and refreshes local SQLite from Supabase when online.
  /// Silently falls back to local SQLite when offline or on network errors.
  Future<void> _pullFromRemoteIfOnline({
    required String table,
    required Map<String, dynamic> Function(Map<String, dynamic> remote)
    toLocalRow,
  }) async {
    final uid = _userId;
    if (uid == null) return;
    if (!await _sync.hasNetworkConnection()) return;

    try {
      await _sync.flushPending();

      final db = await _localDb.database;
      final pending = await db.query(
        'pending_sync',
        columns: ['record_id'],
        where: 'user_id = ? AND table_name = ?',
        whereArgs: [uid, table],
      );
      final pendingIds = pending.map((r) => r['record_id'] as String).toSet();

      final remoteRows = await _client
          .from(table)
          .select()
          .eq('user_id', uid)
          .order('created_at', ascending: false);

      if (remoteRows.isEmpty && pendingIds.isEmpty) {
        final existing = await db.query(
          table,
          columns: ['id'],
          where: 'user_id = ?',
          whereArgs: [uid],
          limit: 1,
        );
        if (existing.isEmpty) return;
      }
      final batch = db.batch();
      if (pendingIds.isEmpty) {
        batch.delete(table, where: 'user_id = ?', whereArgs: [uid]);
      }
      for (final raw in (remoteRows as List<dynamic>)) {
        final remote = Map<String, dynamic>.from(raw as Map);
        final id = remote['id'] as String;
        if (pendingIds.contains(id)) continue;
        batch.insert(
          table,
          toLocalRow(remote),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
      _sync.notifyRemoteUpdated();
    } catch (_) {
      // Offline or transient error: serve local SQLite data.
    }
  }

  Future<void> _pushUpsert({
    required String table,
    required String recordId,
    required Map<String, dynamic> remotePayload,
  }) async {
    final uid = _requireUserId();
    await _sync.enqueueUpsert(
      userId: uid,
      table: table,
      recordId: recordId,
      payload: remotePayload,
    );
    unawaited(_sync.flushPending());
  }

  Future<void> _pushDelete({
    required String table,
    required String recordId,
  }) async {
    final uid = _requireUserId();
    await _sync.enqueueDelete(
      userId: uid,
      table: table,
      recordId: recordId,
    );
    unawaited(_sync.flushPending());
  }
}

class OfflinePeopleRepository extends _BaseOfflineRepository
    implements PeopleRepository {
  OfflinePeopleRepository(super.client, super.localDb, super.sync);

  static const _table = 'people';

  @override
  Future<List<Person>> getAll() async {
    final uid = _userId;
    if (uid == null) return const [];
    _scheduleBackgroundPull(
      table: _table,
      toLocalRow: (r) => _toLocalRow(_fromMap(r), uid),
    );
    final db = await _localDb.database;
    final rows = await db.query(
      _table,
      where: 'user_id = ?',
      whereArgs: [uid],
      orderBy: 'created_at DESC',
    );
    return rows.map(_fromMap).toList();
  }

  @override
  Future<Person?> getById(String id) async {
    final uid = _userId;
    if (uid == null) return null;
    final db = await _localDb.database;
    final rows = await db.query(
      _table,
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, uid],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromMap(rows.first);
  }

  @override
  Future<Person> create(Person person) async {
    final uid = _requireUserId();
    final db = await _localDb.database;
    await db.insert(
      _table,
      _toLocalRow(person, uid),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _pushUpsert(
      table: _table,
      recordId: person.id,
      remotePayload: _toRemoteRow(person, uid),
    );
    return person;
  }

  @override
  Future<Person> update(Person person) async {
    return create(person);
  }

  @override
  Future<void> delete(String id) async {
    final uid = _requireUserId();
    final db = await _localDb.database;
    await db.delete(_table, where: 'id = ? AND user_id = ?', whereArgs: [id, uid]);
    await _pushDelete(table: _table, recordId: id);
  }

  Person _fromMap(Map<String, dynamic> row) => Person(
    id: row['id'] as String,
    name: (row['name'] as String?) ?? '',
    phone: (row['phone'] as String?) ?? '',
    email: (row['email'] as String?) ?? '',
    relation: _enumByName(
      PersonRelation.values,
      row['relation'],
      PersonRelation.other,
    ),
    notes: (row['notes'] as String?) ?? '',
    avatarColorValue: (row['avatar_color_value'] as num?)?.toInt() ?? 0xFF0F766E,
    createdAt: _toDateTime(row['created_at']),
  );

  Map<String, dynamic> _toLocalRow(Person person, String userId) => {
    'id': person.id,
    'user_id': userId,
    'name': person.name,
    'phone': person.phone,
    'email': person.email,
    'relation': person.relation.name,
    'notes': person.notes,
    'avatar_color_value': person.avatarColorValue,
    'created_at': person.createdAt.toUtc().toIso8601String(),
  };

  Map<String, dynamic> _toRemoteRow(Person person, String userId) =>
      _toLocalRow(person, userId);
}

class OfflineLendingRepository extends _BaseOfflineRepository
    implements LendingRepository {
  OfflineLendingRepository(super.client, super.localDb, super.sync);

  static const _table = 'lendings';

  @override
  Future<List<LendingRecord>> getAll() async {
    final uid = _userId;
    if (uid == null) return const [];
    _scheduleBackgroundPull(
      table: _table,
      toLocalRow: (r) => _toLocalRow(_fromMap(r), uid),
    );
    final db = await _localDb.database;
    final rows = await db.query(
      _table,
      where: 'user_id = ?',
      whereArgs: [uid],
      orderBy: 'created_at DESC',
    );
    return rows.map(_fromMap).toList();
  }

  @override
  Future<LendingRecord?> getById(String id) async {
    final uid = _userId;
    if (uid == null) return null;
    final db = await _localDb.database;
    final rows = await db.query(
      _table,
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, uid],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromMap(rows.first);
  }

  @override
  Future<LendingRecord> create(LendingRecord record) async {
    final uid = _requireUserId();
    final db = await _localDb.database;
    await db.insert(
      _table,
      _toLocalRow(record, uid),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _pushUpsert(
      table: _table,
      recordId: record.id,
      remotePayload: _toRemoteRow(record, uid),
    );
    return record;
  }

  @override
  Future<LendingRecord> update(LendingRecord record) async {
    return create(record);
  }

  @override
  Future<void> delete(String id) async {
    final uid = _requireUserId();
    final db = await _localDb.database;
    await db.delete(_table, where: 'id = ? AND user_id = ?', whereArgs: [id, uid]);
    await _pushDelete(table: _table, recordId: id);
  }

  LendingRecord _fromMap(Map<String, dynamic> row) => LendingRecord(
    id: row['id'] as String,
    personId: row['person_id'] as String,
    title: (row['title'] as String?) ?? '',
    principalAmount: _toDecimal(row['principal_amount']),
    interestRate: _toDecimal(row['interest_rate']),
    interestType: _enumByName(
      InterestType.values,
      row['interest_type'],
      InterestType.simple,
    ),
    interestFrequency: _enumByName(
      InterestFrequency.values,
      row['interest_frequency'],
      InterestFrequency.yearly,
    ),
    startDate: _toDateTime(row['start_date']),
    dueDate: _toNullableDateTime(row['due_date']),
    status: _enumByName(LoanStatus.values, row['status'], LoanStatus.active),
    notes: (row['notes'] as String?) ?? '',
    createdAt: _toDateTime(row['created_at']),
  );

  Map<String, dynamic> _toLocalRow(LendingRecord record, String userId) => {
    'id': record.id,
    'user_id': userId,
    'person_id': record.personId,
    'title': record.title,
    'principal_amount': record.principalAmount.toString(),
    'interest_rate': record.interestRate.toString(),
    'interest_type': record.interestType.name,
    'interest_frequency': record.interestFrequency.name,
    'start_date': record.startDate.toUtc().toIso8601String(),
    'due_date': record.dueDate?.toUtc().toIso8601String() ?? '',
    'status': record.status.name,
    'notes': record.notes,
    'created_at': record.createdAt.toUtc().toIso8601String(),
  };

  Map<String, dynamic> _toRemoteRow(LendingRecord record, String userId) => {
    ..._toLocalRow(record, userId),
    'due_date': record.dueDate?.toUtc().toIso8601String(),
  };
}

class OfflineBorrowingRepository extends _BaseOfflineRepository
    implements BorrowingRepository {
  OfflineBorrowingRepository(super.client, super.localDb, super.sync);

  static const _table = 'borrowings';

  @override
  Future<List<BorrowingRecord>> getAll() async {
    final uid = _userId;
    if (uid == null) return const [];
    _scheduleBackgroundPull(
      table: _table,
      toLocalRow: (r) => _toLocalRow(_fromMap(r), uid),
    );
    final db = await _localDb.database;
    final rows = await db.query(
      _table,
      where: 'user_id = ?',
      whereArgs: [uid],
      orderBy: 'created_at DESC',
    );
    return rows.map(_fromMap).toList();
  }

  @override
  Future<BorrowingRecord?> getById(String id) async {
    final uid = _userId;
    if (uid == null) return null;
    final db = await _localDb.database;
    final rows = await db.query(
      _table,
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, uid],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromMap(rows.first);
  }

  @override
  Future<BorrowingRecord> create(BorrowingRecord record) async {
    final uid = _requireUserId();
    final db = await _localDb.database;
    await db.insert(
      _table,
      _toLocalRow(record, uid),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _pushUpsert(
      table: _table,
      recordId: record.id,
      remotePayload: _toRemoteRow(record, uid),
    );
    return record;
  }

  @override
  Future<BorrowingRecord> update(BorrowingRecord record) async {
    return create(record);
  }

  @override
  Future<void> delete(String id) async {
    final uid = _requireUserId();
    final db = await _localDb.database;
    await db.delete(_table, where: 'id = ? AND user_id = ?', whereArgs: [id, uid]);
    await _pushDelete(table: _table, recordId: id);
  }

  BorrowingRecord _fromMap(Map<String, dynamic> row) => BorrowingRecord(
    id: row['id'] as String,
    personId: row['person_id'] as String,
    title: (row['title'] as String?) ?? '',
    principalAmount: _toDecimal(row['principal_amount']),
    interestRate: _toDecimal(row['interest_rate']),
    interestType: _enumByName(
      InterestType.values,
      row['interest_type'],
      InterestType.simple,
    ),
    interestFrequency: _enumByName(
      InterestFrequency.values,
      row['interest_frequency'],
      InterestFrequency.yearly,
    ),
    startDate: _toDateTime(row['start_date']),
    dueDate: _toNullableDateTime(row['due_date']),
    status: _enumByName(LoanStatus.values, row['status'], LoanStatus.active),
    notes: (row['notes'] as String?) ?? '',
    createdAt: _toDateTime(row['created_at']),
  );

  Map<String, dynamic> _toLocalRow(BorrowingRecord record, String userId) => {
    'id': record.id,
    'user_id': userId,
    'person_id': record.personId,
    'title': record.title,
    'principal_amount': record.principalAmount.toString(),
    'interest_rate': record.interestRate.toString(),
    'interest_type': record.interestType.name,
    'interest_frequency': record.interestFrequency.name,
    'start_date': record.startDate.toUtc().toIso8601String(),
    'due_date': record.dueDate?.toUtc().toIso8601String() ?? '',
    'status': record.status.name,
    'notes': record.notes,
    'created_at': record.createdAt.toUtc().toIso8601String(),
  };

  Map<String, dynamic> _toRemoteRow(BorrowingRecord record, String userId) => {
    ..._toLocalRow(record, userId),
    'due_date': record.dueDate?.toUtc().toIso8601String(),
  };
}

class OfflineSplitRepository extends _BaseOfflineRepository
    implements SplitRepository {
  OfflineSplitRepository(super.client, super.localDb, super.sync);

  static const _table = 'splits';

  @override
  Future<List<SplitExpense>> getAll() async {
    final uid = _userId;
    if (uid == null) return const [];
    _scheduleBackgroundPull(
      table: _table,
      toLocalRow: (r) => _toLocalRow(_fromMap(r), uid),
    );
    final db = await _localDb.database;
    final rows = await db.query(
      _table,
      where: 'user_id = ?',
      whereArgs: [uid],
      orderBy: 'created_at DESC',
    );
    return rows.map(_fromMap).toList();
  }

  @override
  Future<SplitExpense?> getById(String id) async {
    final uid = _userId;
    if (uid == null) return null;
    final db = await _localDb.database;
    final rows = await db.query(
      _table,
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, uid],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromMap(rows.first);
  }

  @override
  Future<SplitExpense> create(SplitExpense split) async {
    final uid = _requireUserId();
    final db = await _localDb.database;
    await db.insert(
      _table,
      _toLocalRow(split, uid),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _pushUpsert(
      table: _table,
      recordId: split.id,
      remotePayload: _toRemoteRow(split, uid),
    );
    return split;
  }

  @override
  Future<SplitExpense> update(SplitExpense split) async {
    return create(split);
  }

  @override
  Future<void> delete(String id) async {
    final uid = _requireUserId();
    final db = await _localDb.database;
    await db.delete(_table, where: 'id = ? AND user_id = ?', whereArgs: [id, uid]);
    await _pushDelete(table: _table, recordId: id);
  }

  List<dynamic> _decodeList(Object? raw) {
    if (raw == null) return const [];
    if (raw is List) return raw;
    if (raw is String && raw.isNotEmpty) {
      return jsonDecode(raw) as List<dynamic>;
    }
    return const [];
  }

  SplitExpense _fromMap(Map<String, dynamic> row) {
    final rawParticipants = _decodeList(row['participants']);
    final rawEntries = _decodeList(row['entries']);
    return SplitExpense(
      id: row['id'] as String,
      title: (row['title'] as String?) ?? '',
      totalAmount: _toDecimal(row['total_amount']),
      retainedAmount: _toDecimal(row['retained_amount']),
      splitMethod: _enumByName(
        SplitMethod.values,
        row['split_method'],
        SplitMethod.equal,
      ),
      date: _toDateTime(row['date']),
      dueDate: _toNullableDateTime(row['due_date']),
      participants: rawParticipants
          .map((p) => SplitParticipant.fromJson(Map<String, dynamic>.from(p as Map)))
          .toList(),
      entries: rawEntries
          .map((e) => SplitEntry.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      notes: (row['notes'] as String?) ?? '',
      createdAt: _toDateTime(row['created_at']),
    );
  }

  Map<String, dynamic> _toLocalRow(SplitExpense split, String userId) => {
    'id': split.id,
    'user_id': userId,
    'title': split.title,
    'total_amount': split.totalAmount.toString(),
    'retained_amount': split.retainedAmount.toString(),
    'split_method': split.splitMethod.name,
    'date': split.date.toUtc().toIso8601String(),
    'due_date': split.dueDate?.toUtc().toIso8601String() ?? '',
    'participants': jsonEncode(split.participants.map((p) => p.toJson()).toList()),
    'entries': jsonEncode(split.entries.map((e) => e.toJson()).toList()),
    'notes': split.notes,
    'created_at': split.createdAt.toUtc().toIso8601String(),
  };

  Map<String, dynamic> _toRemoteRow(SplitExpense split, String userId) => {
    'id': split.id,
    'user_id': userId,
    'title': split.title,
    'total_amount': split.totalAmount.toString(),
    'retained_amount': split.retainedAmount.toString(),
    'split_method': split.splitMethod.name,
    'date': split.date.toUtc().toIso8601String(),
    'due_date': split.dueDate?.toUtc().toIso8601String(),
    'participants': split.participants.map((p) => p.toJson()).toList(),
    'entries': split.entries.map((e) => e.toJson()).toList(),
    'notes': split.notes,
    'created_at': split.createdAt.toUtc().toIso8601String(),
  };
}

class OfflineRepaymentRepository extends _BaseOfflineRepository
    implements RepaymentRepository {
  OfflineRepaymentRepository(super.client, super.localDb, super.sync);

  static const _table = 'repayments';

  @override
  Future<List<RepaymentRecord>> getAll() async {
    final uid = _userId;
    if (uid == null) return const [];
    _scheduleBackgroundPull(
      table: _table,
      toLocalRow: (r) => _toLocalRow(_fromMap(r), uid),
    );
    final db = await _localDb.database;
    final rows = await db.query(
      _table,
      where: 'user_id = ?',
      whereArgs: [uid],
      orderBy: 'created_at DESC',
    );
    return rows.map(_fromMap).toList();
  }

  @override
  Future<RepaymentRecord?> getById(String id) async {
    final uid = _userId;
    if (uid == null) return null;
    final db = await _localDb.database;
    final rows = await db.query(
      _table,
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, uid],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromMap(rows.first);
  }

  @override
  Future<RepaymentRecord> create(RepaymentRecord repayment) async {
    final uid = _requireUserId();
    final db = await _localDb.database;
    await db.insert(
      _table,
      _toLocalRow(repayment, uid),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _pushUpsert(
      table: _table,
      recordId: repayment.id,
      remotePayload: _toRemoteRow(repayment, uid),
    );
    return repayment;
  }

  @override
  Future<void> delete(String id) async {
    final uid = _requireUserId();
    final db = await _localDb.database;
    await db.delete(_table, where: 'id = ? AND user_id = ?', whereArgs: [id, uid]);
    await _pushDelete(table: _table, recordId: id);
  }

  RepaymentRecord _fromMap(Map<String, dynamic> row) => RepaymentRecord(
    id: row['id'] as String,
    targetType: _enumByName(
      RepaymentTargetType.values,
      row['target_type'],
      RepaymentTargetType.lending,
    ),
    targetId: row['target_id'] as String,
    personId: row['person_id'] as String,
    participantId: row['participant_id'] as String?,
    principalPaid: _toDecimal(row['principal_paid']),
    interestPaid: _toDecimal(row['interest_paid']),
    totalPaid: _toDecimal(row['total_paid']),
    allocationType: _enumByName(
      RepaymentAllocationType.values,
      row['allocation_type'],
      RepaymentAllocationType.combined,
    ),
    paymentMethod: _enumByName(
      PaymentMethod.values,
      row['payment_method'],
      PaymentMethod.upi,
    ),
    paymentDate: _toDateTime(row['payment_date']),
    referenceNote: (row['reference_note'] as String?) ?? '',
    createdAt: _toDateTime(row['created_at']),
  );

  Map<String, dynamic> _toLocalRow(RepaymentRecord repayment, String userId) => {
    'id': repayment.id,
    'user_id': userId,
    'target_type': repayment.targetType.name,
    'target_id': repayment.targetId,
    'person_id': repayment.personId,
    'participant_id': repayment.participantId,
    'principal_paid': repayment.principalPaid.toString(),
    'interest_paid': repayment.interestPaid.toString(),
    'total_paid': repayment.totalPaid.toString(),
    'allocation_type': repayment.allocationType.name,
    'payment_method': repayment.paymentMethod.name,
    'payment_date': repayment.paymentDate.toUtc().toIso8601String(),
    'reference_note': repayment.referenceNote,
    'created_at': repayment.createdAt.toUtc().toIso8601String(),
  };

  Map<String, dynamic> _toRemoteRow(RepaymentRecord repayment, String userId) =>
      _toLocalRow(repayment, userId);
}

class OfflineSettingsRepository extends _BaseOfflineRepository
    implements SettingsRepository {
  OfflineSettingsRepository(super.client, super.localDb, super.sync);

  static const _settingsTable = 'app_settings';
  static const _profilesTable = 'profiles';

  @override
  Future<AppSettings> getSettings() async {
    final uid = _userId;
    if (uid == null) return const AppSettings();
    _scheduleSettingsPull(uid);
    final db = await _localDb.database;
    final rows = await db.query(
      _settingsTable,
      where: 'user_id = ?',
      whereArgs: [uid],
      limit: 1,
    );
    if (rows.isEmpty) return const AppSettings();
    final row = rows.first;
    final rawAlert = row['show_overdue_alerts'];
    return AppSettings(
      currencyCode: (row['currency_code'] as String?) ?? 'INR',
      dateFormat: (row['date_format'] as String?) ?? 'dd/MM/yyyy',
      themeMode: _enumByName(
        ThemeMode.values,
        row['theme_mode'],
        ThemeMode.system,
      ),
      showOverdueAlerts: rawAlert == 1 || rawAlert == true,
      defaultInterestType: _enumByName(
        InterestType.values,
        row['default_interest_type'],
        InterestType.simple,
      ),
      defaultInterestRate:
          (row['default_interest_rate'] as num?)?.toDouble() ?? 10.0,
    );
  }

  void _scheduleSettingsPull(String uid) {
    if (!_sync.shouldPullTable(_settingsTable)) return;
    _sync.markPulled(_settingsTable);
    unawaited(_pullSettings(uid));
  }

  Future<void> _pullSettings(String uid) async {
    if (!await _sync.hasNetworkConnection()) return;
    try {
      await _sync.flushPending();
      final remote = await _client
          .from(_settingsTable)
          .select()
          .eq('user_id', uid)
          .maybeSingle();
      if (remote == null) return;
      final db = await _localDb.database;
      await db.insert(
        _settingsTable,
        {
          'user_id': uid,
          'currency_code': (remote['currency_code'] as String?) ?? 'INR',
          'date_format': (remote['date_format'] as String?) ?? 'dd/MM/yyyy',
          'theme_mode': (remote['theme_mode'] as String?) ?? 'system',
          'show_overdue_alerts':
              ((remote['show_overdue_alerts'] as bool?) ?? true) ? 1 : 0,
          'default_interest_type':
              (remote['default_interest_type'] as String?) ?? 'simple',
          'default_interest_rate':
              (remote['default_interest_rate'] as num?)?.toDouble() ?? 10.0,
          'updated_at':
              (remote['updated_at'] as String?) ??
              DateTime.now().toUtc().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      _sync.notifyRemoteUpdated();
    } catch (_) {}
  }

  @override
  Future<AppSettings> updateSettings(AppSettings settings) async {
    final uid = _userId;
    if (uid == null) return settings;
    final now = DateTime.now().toUtc().toIso8601String();
    final db = await _localDb.database;
    await db.insert(
      _settingsTable,
      {
        'user_id': uid,
        'currency_code': settings.currencyCode,
        'date_format': settings.dateFormat,
        'theme_mode': settings.themeMode.name,
        'show_overdue_alerts': settings.showOverdueAlerts ? 1 : 0,
        'default_interest_type': settings.defaultInterestType.name,
        'default_interest_rate': settings.defaultInterestRate,
        'updated_at': now,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _pushUpsert(
      table: _settingsTable,
      recordId: uid,
      remotePayload: {
        'user_id': uid,
        'currency_code': settings.currencyCode,
        'date_format': settings.dateFormat,
        'theme_mode': settings.themeMode.name,
        'show_overdue_alerts': settings.showOverdueAlerts,
        'default_interest_type': settings.defaultInterestType.name,
        'default_interest_rate': settings.defaultInterestRate,
        'updated_at': now,
      },
    );
    return settings;
  }

  @override
  Future<UserProfile> getProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      return const UserProfile(
        id: '',
        name: '',
        email: '',
        phone: '',
        isLoggedIn: false,
      );
    }

    _scheduleProfilePull(user);
    final db = await _localDb.database;
    final rows = await db.query(
      _profilesTable,
      where: 'id = ?',
      whereArgs: [user.id],
      limit: 1,
    );
    if (rows.isEmpty) {
      final isAdminEmail =
          (user.email ?? '').trim().toLowerCase() == 'amolmahor50@gmail.com';
      final fallbackName =
          (user.userMetadata?['name'] as String?) ??
          (user.email?.split('@').first ?? 'User');
      return UserProfile(
        id: user.id,
        name: fallbackName,
        email: user.email ?? '',
        phone: user.phone ?? '',
        appRole: isAdminEmail ? AppRole.admin : AppRole.user,
        isActive: true,
        isLoggedIn: true,
      );
    }
    final row = rows.first;
    final rawActive = row['is_active'];
    return UserProfile(
      id: row['id'] as String,
      name: (row['name'] as String?) ?? '',
      email: (row['email'] as String?) ?? (user.email ?? ''),
      phone: (row['phone'] as String?) ?? '',
      role: (row['role'] as String?) ?? 'Personal Finance & Lending',
      appRole: _enumByName(AppRole.values, row['app_role'], AppRole.user),
      isActive: rawActive == null || rawActive == 1 || rawActive == true,
      bio: (row['bio'] as String?) ?? '',
      isLoggedIn: true,
    );
  }

  void _scheduleProfilePull(User user) {
    if (!_sync.shouldPullTable(_profilesTable)) return;
    _sync.markPulled(_profilesTable);
    unawaited(_pullProfile(user));
  }

  Future<void> _pullProfile(User user) async {
    if (!await _sync.hasNetworkConnection()) return;
    try {
      await _sync.flushPending();
      final remote = await _client
          .from(_profilesTable)
          .select()
          .eq('id', user.id)
          .maybeSingle();
      if (remote == null) return;
      final db = await _localDb.database;
      await db.insert(
        _profilesTable,
        {
          'id': user.id,
          'name': (remote['name'] as String?) ?? '',
          'email': (remote['email'] as String?) ?? (user.email ?? ''),
          'phone': (remote['phone'] as String?) ?? '',
          'role': (remote['role'] as String?) ?? 'Personal Finance & Lending',
          'app_role': (remote['app_role'] as String?) ?? 'user',
          'is_active': ((remote['is_active'] as bool?) ?? true) ? 1 : 0,
          'bio': (remote['bio'] as String?) ?? '',
          'updated_at':
              (remote['updated_at'] as String?) ??
              DateTime.now().toUtc().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      _sync.notifyRemoteUpdated();
    } catch (_) {}
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    final uid = _userId;
    if (uid == null) return profile;
    final now = DateTime.now().toUtc().toIso8601String();
    final db = await _localDb.database;
    final localPayload = {
      'id': uid,
      'name': profile.name,
      'email': profile.email,
      'phone': profile.phone,
      'role': profile.role,
      'app_role': profile.appRole.name,
      'is_active': profile.isActive ? 1 : 0,
      'bio': profile.bio,
      'updated_at': now,
    };
    final remotePayload = {
      'id': uid,
      'name': profile.name,
      'email': profile.email,
      'phone': profile.phone,
      'role': profile.role,
      'app_role': profile.appRole.name,
      'is_active': profile.isActive,
      'bio': profile.bio,
      'updated_at': now,
    };
    await db.insert(
      _profilesTable,
      localPayload,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _pushUpsert(
      table: _profilesTable,
      recordId: uid,
      remotePayload: remotePayload,
    );
    return profile;
  }
}
