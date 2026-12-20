import 'dart:convert';
import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/config/supabase_config.dart';
import '../data/local/local_database.dart';
import '../models/app_settings.dart';

class AdminUsersRepository {
  AdminUsersRepository(this._client, this._localDb);

  final SupabaseClient _client;
  final LocalDatabase _localDb;

  Future<List<UserProfile>> getAllUsers() async {
    try {
      final rows = await _client
          .from('profiles')
          .select()
          .order('created_at', ascending: false);
      final users = _mapRows(rows as List<dynamic>);
      await _cacheUsersLocally(users);
      return users;
    } on PostgrestException catch (e) {
      if (e.message.contains('created_at')) {
        final rows = await _client.from('profiles').select();
        final users = _mapRows(rows as List<dynamic>);
        await _cacheUsersLocally(users);
        return users;
      }
      if (e.code == 'PGRST205' ||
          e.message.contains('Could not find the table')) {
        return _getLocalUsersFallback();
      }
      rethrow;
    } catch (_) {
      return _getLocalUsersFallback();
    }
  }

  /// Creates a new Supabase Auth user without replacing the current Admin session.
  Future<void> createUser({
    required String name,
    required String email,
    required String password,
    required AppRole appRole,
  }) async {
    final http = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final uri = Uri.parse('${SupabaseConfig.url}/auth/v1/signup');
      final req = await http.postUrl(uri);
      req.headers.set('apikey', SupabaseConfig.publishableKey);
      req.headers.set('Content-Type', 'application/json');
      req.write(
        jsonEncode({
          'email': email.trim(),
          'password': password,
          'data': {'name': name.trim()},
        }),
      );
      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();
      final decoded = jsonDecode(body);
      if (res.statusCode < 200 || res.statusCode >= 300) {
        final msg = (decoded is Map)
            ? (decoded['msg'] ?? decoded['error_description'] ?? decoded['message'] ?? body)
            : body;
        throw StateError(msg.toString());
      }

      String? newUserId;
      if (decoded is Map) {
        newUserId =
            (decoded['id'] as String?) ??
            ((decoded['user'] is Map) ? decoded['user']['id'] as String? : null);
      }
      if (newUserId == null || newUserId.isEmpty) return;

      final now = DateTime.now().toUtc().toIso8601String();
      final db = await _localDb.database;
      await db.insert(
        'profiles',
        {
          'id': newUserId,
          'name': name.trim(),
          'email': email.trim(),
          'phone': '',
          'role': 'Personal Finance & Lending',
          'app_role': appRole.name,
          'is_active': 1,
          'bio': '',
          'updated_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      try {
        await _client.from('profiles').upsert({
          'id': newUserId,
          'name': name.trim(),
          'email': email.trim(),
          'app_role': appRole.name,
          'is_active': true,
          'updated_at': now,
        });
      } catch (_) {
        // Trigger handle_new_user() already creates the row on Supabase.
      }
    } finally {
      http.close();
    }
  }

  Future<void> _cacheUsersLocally(List<UserProfile> users) async {
    final db = await _localDb.database;
    final now = DateTime.now().toUtc().toIso8601String();
    final batch = db.batch();
    for (final u in users) {
      batch.insert(
        'profiles',
        {
          'id': u.id,
          'name': u.name,
          'email': u.email,
          'phone': u.phone,
          'role': u.role,
          'app_role': u.appRole.name,
          'is_active': u.isActive ? 1 : 0,
          'bio': u.bio,
          'updated_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<UserProfile>> _getLocalUsersFallback() async {
    final db = await _localDb.database;
    final rows = await db.query('profiles', orderBy: 'updated_at DESC');
    if (rows.isNotEmpty) {
      return _mapRows(rows);
    }
    final user = _client.auth.currentUser;
    if (user == null) return const [];
    final isAdminEmail =
        (user.email ?? '').trim().toLowerCase() == 'amolmahor50@gmail.com';
    return [
      UserProfile(
        id: user.id,
        name:
            (user.userMetadata?['name'] as String?) ??
            (user.email?.split('@').first ?? 'User'),
        email: user.email ?? '',
        phone: user.phone ?? '',
        appRole: isAdminEmail ? AppRole.admin : AppRole.user,
        isActive: true,
        isLoggedIn: true,
      ),
    ];
  }

  List<UserProfile> _mapRows(List<dynamic> rows) {
    return rows.map((raw) {
      final row = Map<String, dynamic>.from(raw as Map);
      final rawActive = row['is_active'];
      return UserProfile(
        id: row['id'] as String,
        name: (row['name'] as String?) ?? '',
        email: (row['email'] as String?) ?? '',
        phone: (row['phone'] as String?) ?? '',
        role: (row['role'] as String?) ?? 'Personal Finance & Lending',
        appRole: _parseRole(row['app_role']),
        isActive: rawActive == null || rawActive == 1 || rawActive == true,
        bio: (row['bio'] as String?) ?? '',
        isLoggedIn: false,
      );
    }).toList();
  }

  Future<void> updateUserAccess({
    required String userId,
    required AppRole appRole,
    required bool isActive,
  }) async {
    final now = DateTime.now().toUtc().toIso8601String();
    final db = await _localDb.database;
    await db.update(
      'profiles',
      {
        'app_role': appRole.name,
        'is_active': isActive ? 1 : 0,
        'updated_at': now,
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
    try {
      await _client
          .from('profiles')
          .update({
            'app_role': appRole.name,
            'is_active': isActive,
            'updated_at': now,
          })
          .eq('id', userId);
    } on PostgrestException catch (e) {
      if (e.code != 'PGRST205' &&
          !e.message.contains('Could not find the table')) {
        rethrow;
      }
    }
  }

  static AppRole _parseRole(Object? raw) {
    final val = raw?.toString();
    return AppRole.values.firstWhere(
      (r) => r.name == val,
      orElse: () => AppRole.user,
    );
  }
}
