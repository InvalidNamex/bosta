import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('bosta.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 5,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('DROP TABLE IF EXISTS meters');
      await _createDB(db, newVersion);
    }
    if (oldVersion < 5) {
      // Robust check for created_at column in meter_procedures
      final List<Map<String, dynamic>> columns = await db.rawQuery(
        'PRAGMA table_info(meter_procedures)',
      );
      final bool hasCreatedAt = columns.any(
        (column) => column['name'] == 'created_at',
      );

      if (!hasCreatedAt) {
        try {
          await db.execute(
            'ALTER TABLE meter_procedures ADD COLUMN created_at TEXT',
          );
        } catch (e) {
          // If ALTER failed (e.g. table missing), ensure it's created
          await _createDB(db, newVersion);
        }
      }
    }
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const integerType = 'INTEGER NOT NULL';

    // Actually, meter reading is usually a number. Let's use TEXT to avoid overflow or formatting issues.

    // Meter Table
    await db.execute('''
CREATE TABLE IF NOT EXISTS meters (
  id $idType,
  meter_number $textType,
  meter_name TEXT,
  address TEXT,
  reading TEXT
)
''');

    // Procedure Table
    await db.execute('''
CREATE TABLE IF NOT EXISTS procedures (
  id $idType,
  procedure $textType
)
''');

    // MeterProcedures Table
    await db.execute('''
CREATE TABLE IF NOT EXISTS meter_procedures (
  id $idType,
  meter_id $integerType,
  procedure_id $integerType,
  created_at TEXT,
  FOREIGN KEY (meter_id) REFERENCES meters (id) ON DELETE CASCADE,
  FOREIGN KEY (procedure_id) REFERENCES procedures (id) ON DELETE CASCADE
)
''');
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }

  // --- Procedures CRUD ---
  Future<int> createProcedure(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('procedures', row);
  }

  Future<List<Map<String, dynamic>>> readAllProcedures() async {
    final db = await instance.database;
    return await db.query('procedures');
  }

  Future<int> updateProcedure(Map<String, dynamic> row) async {
    final db = await instance.database;
    int id = row['id'];
    return await db.update('procedures', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteProcedure(int id) async {
    final db = await instance.database;
    return await db.delete('procedures', where: 'id = ?', whereArgs: [id]);
  }

  // --- Meters CRUD ---
  Future<int> createMeter(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('meters', row);
  }

  Future<List<Map<String, dynamic>>> readAllMeters() async {
    final db = await instance.database;
    return await db.query('meters');
  }

  Future<List<Map<String, dynamic>>> searchMeters(String query) async {
    final db = await instance.database;
    return await db.query(
      'meters',
      where: 'meter_number LIKE ? OR meter_name LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );
  }

  Future<int> updateMeter(Map<String, dynamic> row) async {
    final db = await instance.database;
    int id = row['id'];
    return await db.update('meters', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteMeter(int id) async {
    final db = await instance.database;
    return await db.delete('meters', where: 'id = ?', whereArgs: [id]);
  }

  // --- MeterProcedures CRUD ---
  Future<int> createMeterProcedure(Map<String, dynamic> row) async {
    final db = await instance.database;
    // Add current timestamp if not present
    final Map<String, dynamic> newRow = Map.of(row);
    if (!newRow.containsKey('created_at')) {
      newRow['created_at'] = DateTime.now().toIso8601String();
    }
    return await db.insert('meter_procedures', newRow);
  }

  Future<List<Map<String, dynamic>>> readMeterProcedures(int meterId) async {
    final db = await instance.database;
    // Join with procedures table to get procedure name
    return await db.rawQuery(
      '''
      SELECT mp.id, mp.meter_id, mp.procedure_id, mp.created_at, p.procedure as procedure_name
      FROM meter_procedures mp
      INNER JOIN procedures p ON mp.procedure_id = p.id
      WHERE mp.meter_id = ?
    ''',
      [meterId],
    );
  }

  Future<int> deleteMeterProcedure(int id) async {
    final db = await instance.database;
    return await db.delete(
      'meter_procedures',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- Backup & Restore ---

  /// Get the path to the database file
  Future<String> getDatabasePath() async {
    final dbPath = await getDatabasesPath();
    return join(dbPath, 'bosta.db');
  }

  /// Backup the database to the specified path
  Future<void> backupDatabase(String destinationPath) async {
    // Close the database connection before copying
    final db = await instance.database;
    await db.close();
    _database = null;

    try {
      final sourcePath = await getDatabasePath();
      final sourceFile = File(sourcePath);

      if (await sourceFile.exists()) {
        await sourceFile.copy(destinationPath);
      } else {
        throw Exception('Database file not found');
      }
    } finally {
      // Reopen the database
      _database = await _initDB('bosta.db');
    }
  }

  /// Restore the database from the specified backup file
  Future<void> restoreDatabase(String backupPath) async {
    // Close the database connection before restoring
    final db = await instance.database;
    await db.close();
    _database = null;

    try {
      final backupFile = File(backupPath);
      final destinationPath = await getDatabasePath();

      if (await backupFile.exists()) {
        // Delete existing database
        final existingDb = File(destinationPath);
        if (await existingDb.exists()) {
          await existingDb.delete();
        }

        // Copy backup to database location
        await backupFile.copy(destinationPath);
      } else {
        throw Exception('Backup file not found');
      }
    } finally {
      // Reopen the database
      _database = await _initDB('bosta.db');
    }
  }
}
