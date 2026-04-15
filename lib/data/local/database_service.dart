import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../core/models/reminder.dart';
import '../../core/models/user_profile.dart';

class DatabaseService {
  DatabaseService._();

  static final DatabaseService instance = DatabaseService._();
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'georeminder.db');
    return openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE user_profile (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            mobile TEXT NOT NULL,
            year INTEGER NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE alert_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            message TEXT NOT NULL,
            time TEXT NOT NULL,
            location TEXT NOT NULL,
            checklist_json TEXT,
            time_start_min INTEGER,
            time_end_min INTEGER,
            triggered_at TEXT,
            trigger_distance INTEGER DEFAULT 300,
            is_triggered INTEGER DEFAULT 0,
            is_done INTEGER DEFAULT 0
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE alert_history ADD COLUMN checklist_json TEXT');
          await db.execute('ALTER TABLE alert_history ADD COLUMN time_start_min INTEGER');
          await db.execute('ALTER TABLE alert_history ADD COLUMN time_end_min INTEGER');
          await db.execute('ALTER TABLE alert_history ADD COLUMN is_done INTEGER DEFAULT 0');
        }
      },
    );
  }

  Future<void> saveUser(UserProfile profile) async {
    final db = await database;
    await db.delete('user_profile');
    await db.insert('user_profile', profile.toMap());
  }

  Future<UserProfile?> getUser() async {
    final db = await database;
    final rows = await db.query('user_profile', limit: 1);
    if (rows.isEmpty) return null;
    return UserProfile.fromMap(rows.first);
  }

  Future<int> insertReminder(Reminder reminder) async {
    final db = await database;
    return db.insert('alert_history', reminder.toMap());
  }

  Future<List<Reminder>> getReminders() async {
    final db = await database;
    final rows = await db.query('alert_history', orderBy: 'id DESC');
    return rows.map(Reminder.fromMap).toList();
  }

  Future<void> markReminderTriggered(Reminder reminder) async {
    if (reminder.id == null) return;
    final db = await database;
    await db.update(
      'alert_history',
      {
        'is_triggered': 1,
        'triggered_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [reminder.id],
    );
  }

  Future<void> markReminderDone(int reminderId) async {
    final db = await database;
    await db.update(
      'alert_history',
      {
        'is_done': 1,
        'is_triggered': 1,
        'triggered_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [reminderId],
    );
  }
}
