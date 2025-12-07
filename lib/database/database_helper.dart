import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'notes.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE notes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            text TEXT
          )
        ''');
      },
    );
  }

  // INSERT
  Future<int> addNote(String title, String text) async {
    final db = await database;
    return await db.insert('notes', {
      'title': title,
      'text': text,
    });
  }

  // READ ALL
  Future<List<Map<String, dynamic>>> getNotes() async {
    final db = await database;
    return await db.query("notes", orderBy: "id DESC");
  }

  // UPDATE
  Future<int> updateNote(int id, String title, String text) async {
    final db = await database;
    return await db.update(
      "notes",
      {'title': title, 'text': text},
      where: "id = ?",
      whereArgs: [id],
    );
  }

  // DELETE
  Future<int> deleteNote(int id) async {
    final db = await database;
    return await db.delete(
      "notes",
      where: "id = ?",
      whereArgs: [id],
    );
  }
}
