import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/machine.dart';
import '../models/daily_stat.dart';
import 'database_seeder.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('machinery.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const textTypeNullable = 'TEXT';
    const intType = 'INTEGER NOT NULL';
    const boolType = 'INTEGER NOT NULL DEFAULT 0';

    await db.execute('''
      CREATE TABLE machines (
        id $idType,
        name $textType,
        number $textType,
        serial_number $textType,
        company $textTypeNullable,
        image_path $textTypeNullable,
        created_at $textTypeNullable,
        updated_at $textTypeNullable
      )
    ''');

    await db.execute('''
      CREATE TABLE daily_stats (
        id $idType,
        machine_id $intType,
        date $textType,
        day $textType,
        operating_hours $intType DEFAULT 0,
        is_operational $boolType,
        company $textTypeNullable,
        notes $textTypeNullable,
        message $textTypeNullable,
        images_json $textTypeNullable,
        location $textTypeNullable,
        created_at $textTypeNullable,
        updated_at $textTypeNullable,
        FOREIGN KEY (machine_id) REFERENCES machines (id) ON DELETE SET NULL
      )
    ''');

    await DatabaseSeeder.seedDatabase(db);
  }

  Future<int> insertMachine(Machine machine) async {
    final db = await database;
    return await db.insert('machines', machine.toMap());
  }

  Future<List<Machine>> getMachines({String? searchQuery}) async {
    final db = await database;
    
    List<Map<String, dynamic>> maps;
    
    if (searchQuery != null && searchQuery.isNotEmpty) {
      maps = await db.query(
        'machines',
        where: 'name LIKE ? OR number LIKE ? OR serial_number LIKE ? OR company LIKE ?',
        whereArgs: ['%$searchQuery%', '%$searchQuery%', '%$searchQuery%', '%$searchQuery%'],
        orderBy: 'created_at DESC',
      );
    } else {
      maps = await db.query('machines', orderBy: 'created_at DESC');
    }

    return maps.map((map) => Machine.fromMap(map)).toList();
  }

  Future<Machine?> getMachine(int id) async {
    final db = await database;
    final maps = await db.query(
      'machines',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return Machine.fromMap(maps.first);
  }

  Future<int> updateMachine(Machine machine) async {
    final db = await database;
    return await db.update(
      'machines',
      machine.toMap(),
      where: 'id = ?',
      whereArgs: [machine.id],
    );
  }

  Future<int> deleteMachine(int id) async {
    final db = await database;
    return await db.delete(
      'machines',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> insertDailyStat(DailyStat stat) async {
    final db = await database;
    return await db.insert('daily_stats', stat.toMap());
  }

  Future<List<DailyStat>> getDailyStats({
    String? searchQuery,
    int? machineId,
    DateTime? specificDate,
    DateTime? dateFrom,
    DateTime? dateTo,
  }) async {
    final db = await database;
    
    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (machineId != null) {
      whereClause = 'machine_id = ?';
      whereArgs.add(machineId);
    }

    if (specificDate != null) {
      if (whereClause.isNotEmpty) whereClause += ' AND ';
      whereClause += 'date = ?';
      whereArgs.add(specificDate.toIso8601String().split('T')[0]);
    }

    if (dateFrom != null && dateTo != null) {
      if (whereClause.isNotEmpty) whereClause += ' AND ';
      whereClause += 'date BETWEEN ? AND ?';
      whereArgs.add(dateFrom.toIso8601String().split('T')[0]);
      whereArgs.add(dateTo.toIso8601String().split('T')[0]);
    }

    if (searchQuery != null && searchQuery.isNotEmpty) {
      if (whereClause.isNotEmpty) whereClause += ' AND ';
      whereClause += '(company LIKE ? OR notes LIKE ? OR location LIKE ?)';
      whereArgs.add('%$searchQuery%');
      whereArgs.add('%$searchQuery%');
      whereArgs.add('%$searchQuery%');
    }

    final maps = await db.rawQuery('''
      SELECT daily_stats.*, machines.name as machine_name, machines.number as machine_number
      FROM daily_stats
      LEFT JOIN machines ON daily_stats.machine_id = machines.id
      ${whereClause.isNotEmpty ? 'WHERE $whereClause' : ''}
      ORDER BY daily_stats.date DESC, daily_stats.created_at DESC
    ''', whereArgs);

    return maps.map((map) => DailyStat.fromMap(map)).toList();
  }

  Future<DailyStat?> getDailyStat(int id) async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT daily_stats.*, machines.name as machine_name, machines.number as machine_number
      FROM daily_stats
      LEFT JOIN machines ON daily_stats.machine_id = machines.id
      WHERE daily_stats.id = ?
      LIMIT 1
    ''', [id]);

    if (maps.isEmpty) return null;
    return DailyStat.fromMap(maps.first);
  }

  Future<int> updateDailyStat(DailyStat stat) async {
    final db = await database;
    return await db.update(
      'daily_stats',
      stat.toMap(),
      where: 'id = ?',
      whereArgs: [stat.id],
    );
  }

  Future<int> deleteDailyStat(int id) async {
    final db = await database;
    return await db.delete(
      'daily_stats',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    final db = await database;
    db.close();
  }
}
