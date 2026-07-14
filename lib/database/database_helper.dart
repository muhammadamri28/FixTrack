import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/report_model.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();
  static const String _databaseName = 'fixtrack.db';
  static const int _databaseVersion = 1;
  static const String reportsTable = 'reports';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, _databaseName);

    return openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $reportsTable (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            category TEXT NOT NULL,
            description TEXT NOT NULL,
            location TEXT NOT NULL,
            priority TEXT NOT NULL,
            status TEXT NOT NULL,
            photo_path TEXT,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_reports_status ON $reportsTable(status)',
        );
        await db.execute(
          'CREATE INDEX idx_reports_updated_at ON $reportsTable(updated_at)',
        );
      },
    );
  }

  Future<List<ReportModel>> getReports() async {
    final db = await database;
    final result = await db.query(
      reportsTable,
      orderBy: 'updated_at DESC',
    );
    return result.map(ReportModel.fromMap).toList();
  }

  Future<ReportModel?> getReportById(int id) async {
    final db = await database;
    final result = await db.query(
      reportsTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return ReportModel.fromMap(result.first);
  }

  Future<int> insertReport(ReportModel report) async {
    final db = await database;
    final data = report.toMap()..remove('id');
    return db.insert(
      reportsTable,
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateReport(ReportModel report) async {
    if (report.id == null) {
      throw ArgumentError('ID laporan wajib tersedia untuk proses update.');
    }
    final db = await database;
    final data = report.toMap()..remove('id');
    return db.update(
      reportsTable,
      data,
      where: 'id = ?',
      whereArgs: [report.id],
    );
  }

  Future<int> deleteReport(int id) async {
    final db = await database;
    return db.delete(
      reportsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteAllReports() async {
    final db = await database;
    await db.delete(reportsTable);
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
