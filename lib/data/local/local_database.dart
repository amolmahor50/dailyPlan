import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Local SQLite database for offline-first storage and pending Supabase sync.
class LocalDatabase {
  LocalDatabase._();

  static final LocalDatabase instance = LocalDatabase._();

  static const _dbName = 'lend_ledger_offline.db';
  static const _dbVersion = 5;

  Database? _db;

  Future<Database> get database async {
    final existing = _db;
    if (existing != null && existing.isOpen) return existing;
    _db = await _open();
    return _db!;
  }

  Future<void> init() async {
    await database;
  }

  Future<Database> _open() async {
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, _dbName);
    return openDatabase(
      dbPath,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE people (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            name TEXT NOT NULL,
            phone TEXT NOT NULL DEFAULT '',
            email TEXT NOT NULL DEFAULT '',
            relation TEXT NOT NULL DEFAULT 'other',
            notes TEXT NOT NULL DEFAULT '',
            avatar_color_value INTEGER NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE lendings (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            person_id TEXT NOT NULL,
            title TEXT NOT NULL,
            principal_amount TEXT NOT NULL,
            interest_rate TEXT NOT NULL DEFAULT '0',
            interest_type TEXT NOT NULL DEFAULT 'simple',
            interest_frequency TEXT NOT NULL DEFAULT 'yearly',
            start_date TEXT NOT NULL,
            due_date TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'active',
            notes TEXT NOT NULL DEFAULT '',
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE borrowings (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            person_id TEXT NOT NULL,
            title TEXT NOT NULL,
            principal_amount TEXT NOT NULL,
            interest_rate TEXT NOT NULL DEFAULT '0',
            interest_type TEXT NOT NULL DEFAULT 'simple',
            interest_frequency TEXT NOT NULL DEFAULT 'yearly',
            start_date TEXT NOT NULL,
            due_date TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'active',
            notes TEXT NOT NULL DEFAULT '',
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE splits (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            title TEXT NOT NULL,
            total_amount TEXT NOT NULL,
            retained_amount TEXT NOT NULL DEFAULT '0',
            split_method TEXT NOT NULL DEFAULT 'equal',
            date TEXT NOT NULL,
            due_date TEXT NOT NULL,
            participants TEXT NOT NULL DEFAULT '[]',
            entries TEXT NOT NULL DEFAULT '[]',
            notes TEXT NOT NULL DEFAULT '',
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE repayments (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            target_type TEXT NOT NULL,
            target_id TEXT NOT NULL,
            person_id TEXT NOT NULL,
            participant_id TEXT,
            principal_paid TEXT NOT NULL DEFAULT '0',
            interest_paid TEXT NOT NULL DEFAULT '0',
            total_paid TEXT NOT NULL,
            allocation_type TEXT NOT NULL,
            payment_method TEXT NOT NULL,
            payment_date TEXT NOT NULL,
            reference_note TEXT NOT NULL DEFAULT '',
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE app_settings (
            user_id TEXT PRIMARY KEY,
            currency_code TEXT NOT NULL DEFAULT 'INR',
            date_format TEXT NOT NULL DEFAULT 'dd/MM/yyyy',
            language_code TEXT NOT NULL DEFAULT 'en',
            theme_mode TEXT NOT NULL DEFAULT 'system',
            show_overdue_alerts INTEGER NOT NULL DEFAULT 1,
            default_interest_type TEXT NOT NULL DEFAULT 'simple',
            default_interest_rate REAL NOT NULL DEFAULT 10.0,
            updated_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE profiles (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL DEFAULT '',
            email TEXT NOT NULL DEFAULT '',
            phone TEXT NOT NULL DEFAULT '',
            role TEXT NOT NULL DEFAULT 'Personal Finance & Lending',
            app_role TEXT NOT NULL DEFAULT 'user',
            plan TEXT NOT NULL DEFAULT 'free',
            is_active INTEGER NOT NULL DEFAULT 1,
            bio TEXT NOT NULL DEFAULT '',
            updated_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE pending_sync (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id TEXT NOT NULL,
            table_name TEXT NOT NULL,
            record_id TEXT NOT NULL,
            operation TEXT NOT NULL,
            payload TEXT,
            created_at TEXT NOT NULL,
            UNIQUE(user_id, table_name, record_id)
          )
        ''');

        await db.execute('''
          CREATE TABLE translation_cache (
            cache_key TEXT PRIMARY KEY,
            target_lang TEXT NOT NULL,
            translated_text TEXT NOT NULL
          )
        ''');

        await _createIndexes(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE app_settings ADD COLUMN language_code TEXT NOT NULL DEFAULT 'en'",
          );
        }
        if (oldVersion < 3) {
          await db.execute(
            "ALTER TABLE profiles ADD COLUMN app_role TEXT NOT NULL DEFAULT 'user'",
          );
          await db.execute(
            "ALTER TABLE profiles ADD COLUMN plan TEXT NOT NULL DEFAULT 'free'",
          );
          await db.execute(
            'ALTER TABLE profiles ADD COLUMN is_active INTEGER NOT NULL DEFAULT 1',
          );
        }
        if (oldVersion < 4) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS translation_cache (
              cache_key TEXT PRIMARY KEY,
              target_lang TEXT NOT NULL,
              translated_text TEXT NOT NULL
            )
          ''');
        }
        if (oldVersion < 5) {
          await _createIndexes(db);
        }
      },
    );
  }

  /// Indexes that match the repository filter and sort columns.
  static Future<void> _createIndexes(Database db) async {
    const statements = [
      'CREATE INDEX IF NOT EXISTS idx_people_user ON people (user_id, created_at DESC)',
      'CREATE INDEX IF NOT EXISTS idx_lendings_user ON lendings (user_id, created_at DESC)',
      'CREATE INDEX IF NOT EXISTS idx_lendings_person ON lendings (user_id, person_id)',
      'CREATE INDEX IF NOT EXISTS idx_borrowings_user ON borrowings (user_id, created_at DESC)',
      'CREATE INDEX IF NOT EXISTS idx_borrowings_person ON borrowings (user_id, person_id)',
      'CREATE INDEX IF NOT EXISTS idx_splits_user ON splits (user_id, created_at DESC)',
      'CREATE INDEX IF NOT EXISTS idx_repayments_user ON repayments (user_id, created_at DESC)',
      'CREATE INDEX IF NOT EXISTS idx_repayments_target ON repayments (user_id, target_type, target_id)',
      'CREATE INDEX IF NOT EXISTS idx_pending_sync_user ON pending_sync (user_id, id)',
      'CREATE INDEX IF NOT EXISTS idx_translation_lang ON translation_cache (target_lang)',
    ];
    for (final sql in statements) {
      await db.execute(sql);
    }
  }

  /// Clears all local user-scoped data (optional, e.g., on explicit wipe).
  Future<void> clearUserData(String userId) async {
    final db = await database;
    for (final table in [
      'people',
      'lendings',
      'borrowings',
      'splits',
      'repayments',
      'app_settings',
      'pending_sync',
    ]) {
      await db.delete(table, where: 'user_id = ?', whereArgs: [userId]);
    }
    await db.delete('profiles', where: 'id = ?', whereArgs: [userId]);
  }
}
