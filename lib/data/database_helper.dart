import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/task.dart';


class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal(); // singleton

  static const String _table = 'tasks';
  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'tasks.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT,
            dueDate TEXT NOT NULL,
            isCompleted INTEGER NOT NULL DEFAULT 0,
            priority INTEGER NOT NULL DEFAULT 1
          )
        ''');
      },
    );
  }

  Future<int> insertTask(Task task) async {
    final db = await database;
    final map = task.toMap()..remove('id');
    return db.insert(_table, map);
  }

  Future<List<Task>> getAllTasks() async {
    final db = await database;
    final rows = await db.query(_table);
    return rows.map((row) => Task.fromMap(row)).toList();
  }

  Future<int> updateTask(Task task) async {
    final db = await database;
    return db.update(_table, task.toMap(),
        where: 'id = ?', whereArgs: [task.id]);
  }

  Future<int> deleteTask(int id) async {
    final db = await database;
    return db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }
}
