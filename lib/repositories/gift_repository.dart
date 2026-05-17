import 'package:sqflite/sqflite.dart';
import 'package:renqing_app/models/gift.dart';
import 'package:renqing_app/repositories/database_helper.dart';

class GiftRepository {
  final DatabaseHelper _dbHelper;

  GiftRepository(this._dbHelper);

  Future<Database> get _db => _dbHelper.database;

  Future<int> insert(Gift gift) async {
    final db = await _db;
    return await db.transaction<int>((txn) async {
      return await txn.insert('gifts', gift.toMap());
    });
  }

  Future<List<Gift>> getAll({GiftDirection? direction, String? searchName}) async {
    final db = await _db;
    final where = <String>[];
    final whereArgs = <dynamic>[];

    if (direction != null) {
      where.add('direction = ?');
      whereArgs.add(direction.index);
    }
    if (searchName != null && searchName.isNotEmpty) {
      where.add('name LIKE ?');
      whereArgs.add('%$searchName%');
    }

    final rows = await db.query(
      'gifts',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'date DESC',
    );

    return rows.map((row) => Gift.fromMap(row)).toList();
  }

  Future<Gift?> getById(int id) async {
    final db = await _db;
    final rows = await db.query('gifts', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Gift.fromMap(rows.first);
  }

  Future<void> update(Gift gift) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.update(
        'gifts',
        gift.toMap(),
        where: 'id = ?',
        whereArgs: [gift.id],
      );
    });
  }

  Future<void> delete(int id) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.delete('gifts', where: 'id = ?', whereArgs: [id]);
    });
  }

  Future<List<Gift>> search(String query) async {
    return getAll(searchName: query);
  }

  Future<List<Map<String, dynamic>>> getYearlyTotals() async {
    final db = await _db;
    return await db.rawQuery('''
      SELECT
        CAST(substr(date, 1, 4) AS INTEGER) as year,
        SUM(CASE WHEN direction = ${GiftDirection.sent.index} THEN amount ELSE 0 END) as sent,
        SUM(CASE WHEN direction = ${GiftDirection.received.index} THEN amount ELSE 0 END) as received
      FROM gifts
      GROUP BY year
      ORDER BY year
    ''');
  }

  Future<List<Map<String, dynamic>>> getTotalsByPerson() async {
    final db = await _db;
    final sent = GiftDirection.sent.index;
    final received = GiftDirection.received.index;
    return await db.rawQuery('''
      SELECT
        name,
        SUM(CASE WHEN direction = $sent THEN amount ELSE 0 END) as sent,
        SUM(CASE WHEN direction = $received THEN amount ELSE 0 END) as received,
        SUM(CASE WHEN direction = $received THEN amount ELSE 0 END) -
        SUM(CASE WHEN direction = $sent THEN amount ELSE 0 END) as net
      FROM gifts
      GROUP BY name
      ORDER BY net DESC
    ''');
  }

  Future<Map<String, Map<String, double>>> getTotalsByOccasionSplit() async {
    final db = await _db;
    final sent = GiftDirection.sent.index;
    final received = GiftDirection.received.index;

    final sentRows = await db.rawQuery('''
      SELECT occasion, SUM(amount) as total
      FROM gifts WHERE direction = $sent
      GROUP BY occasion
    ''');
    final receivedRows = await db.rawQuery('''
      SELECT occasion, SUM(amount) as total
      FROM gifts WHERE direction = $received
      GROUP BY occasion
    ''');

    return {
      'sent': {for (final r in sentRows) r['occasion'] as String: (r['total'] as num).toDouble()},
      'received': {for (final r in receivedRows) r['occasion'] as String: (r['total'] as num).toDouble()},
    };
  }
}
