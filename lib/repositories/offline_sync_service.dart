import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/local/local_database.dart';

typedef VoidCallback = void Function();

/// Manages the local `pending_sync` queue and replays offline mutations to
/// Supabase whenever network connectivity is available.
class OfflineSyncService {
  OfflineSyncService({
    required this.client,
    required this.localDb,
  });

  final SupabaseClient client;
  final LocalDatabase localDb;

  StreamSubscription<List<ConnectivityResult>>? _connSub;
  bool _isSyncing = false;
  VoidCallback? onRemoteUpdated;
  final Map<String, DateTime> _lastPulledAt = {};
  Timer? _notifyDebounce;

  static const List<String> _tableOrder = [
    'profiles',
    'app_settings',
    'people',
    'lendings',
    'borrowings',
    'splits',
    'repayments',
  ];

  bool shouldPullTable(String table) {
    final last = _lastPulledAt[table];
    if (last == null) return true;
    return DateTime.now().difference(last) > const Duration(seconds: 30);
  }

  void markPulled(String table) {
    _lastPulledAt[table] = DateTime.now();
  }

  void notifyRemoteUpdated() {
    _notifyDebounce?.cancel();
    _notifyDebounce = Timer(const Duration(milliseconds: 250), () {
      onRemoteUpdated?.call();
    });
  }

  void startListening({VoidCallback? onSynced}) {
    _connSub?.cancel();
    _connSub = Connectivity().onConnectivityChanged.listen((results) async {
      final hasNetwork = results.any((r) => r != ConnectivityResult.none);
      if (hasNetwork && client.auth.currentUser != null) {
        final didSync = await flushPending();
        if (didSync) {
          onSynced?.call();
        }
      }
    });
  }

  void dispose() {
    _notifyDebounce?.cancel();
    _connSub?.cancel();
    _connSub = null;
  }

  Future<bool> hasNetworkConnection() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      return false;
    }
  }

  Future<void> enqueueUpsert({
    required String userId,
    required String table,
    required String recordId,
    required Map<String, dynamic> payload,
  }) async {
    final db = await localDb.database;
    await db.insert(
      'pending_sync',
      {
        'user_id': userId,
        'table_name': table,
        'record_id': recordId,
        'operation': 'upsert',
        'payload': jsonEncode(payload),
        'created_at': DateTime.now().toUtc().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> enqueueDelete({
    required String userId,
    required String table,
    required String recordId,
  }) async {
    final db = await localDb.database;
    await db.insert(
      'pending_sync',
      {
        'user_id': userId,
        'table_name': table,
        'record_id': recordId,
        'operation': 'delete',
        'payload': null,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> clearPendingItem({
    required String userId,
    required String table,
    required String recordId,
  }) async {
    final db = await localDb.database;
    await db.delete(
      'pending_sync',
      where: 'user_id = ? AND table_name = ? AND record_id = ?',
      whereArgs: [userId, table, recordId],
    );
  }

  /// Flushes queued offline mutations to Supabase in dependency order.
  /// Returns `true` if at least one item was synced.
  Future<bool> flushPending() async {
    final uid = client.auth.currentUser?.id;
    if (uid == null || _isSyncing) return false;
    if (!await hasNetworkConnection()) return false;

    _isSyncing = true;
    var syncedAny = false;
    try {
      final db = await localDb.database;
      final rows = await db.query(
        'pending_sync',
        where: 'user_id = ?',
        whereArgs: [uid],
        orderBy: 'id ASC',
      );
      if (rows.isEmpty) return false;

      final sorted = List<Map<String, Object?>>.from(rows)
        ..sort((a, b) {
          final ta = _tableOrder.indexOf(a['table_name'] as String);
          final tb = _tableOrder.indexOf(b['table_name'] as String);
          if (ta != tb) return ta.compareTo(tb);
          return (a['id'] as int).compareTo(b['id'] as int);
        });

      for (final row in sorted) {
        final table = row['table_name'] as String;
        final recordId = row['record_id'] as String;
        final operation = row['operation'] as String;
        final payloadRaw = row['payload'] as String?;

        try {
          if (operation == 'delete') {
            final keyCol = table == 'profiles'
                ? 'id'
                : (table == 'app_settings' ? 'user_id' : 'id');
            await client
                .from(table)
                .delete()
                .eq(keyCol, recordId)
                .eq(table == 'profiles' ? 'id' : 'user_id', uid);
          } else if (payloadRaw != null) {
            final payload = Map<String, dynamic>.from(
              jsonDecode(payloadRaw) as Map,
            );
            await client.from(table).upsert(payload);
          }

          await clearPendingItem(
            userId: uid,
            table: table,
            recordId: recordId,
          );
          syncedAny = true;
        } catch (_) {
          // Keep in queue for retry when online / DB permissions are ready.
        }
      }
      return syncedAny;
    } finally {
      _isSyncing = false;
    }
  }
}
