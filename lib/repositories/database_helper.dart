import 'dart:math';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static const _databaseName = 'renqing.db';
  static const _databaseVersion = 1;

  Database? _database;
  final bool _inMemory;

  DatabaseHelper({bool inMemory = false}) : _inMemory = inMemory;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = _inMemory
        ? join(await getDatabasesPath(), 'renqing_test_${Random().nextInt(999999)}.db')
        : join(await getDatabasesPath(), _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      singleInstance: !_inMemory,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE gifts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        amount REAL NOT NULL,
        direction INTEGER NOT NULL,
        occasion TEXT NOT NULL,
        date TEXT NOT NULL,
        note TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('CREATE INDEX idx_gifts_name ON gifts(name)');
    await db.execute('CREATE INDEX idx_gifts_date ON gifts(date)');
    await db.execute('CREATE INDEX idx_gifts_direction ON gifts(direction)');
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
