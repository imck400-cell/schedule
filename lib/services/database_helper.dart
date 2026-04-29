import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/course.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('courses.db');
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
    await db.execute('''
CREATE TABLE courses (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  gregorianDate TEXT NOT NULL UNIQUE,
  hijriDate TEXT NOT NULL,
  dayName TEXT NOT NULL,
  schoolName TEXT NOT NULL,
  courseTitle TEXT NOT NULL,
  status TEXT NOT NULL
)
''');
  }

  Future<int> insertCourse(Course course) async {
    final db = await instance.database;
    try {
      return await db.insert('courses', course.toMap());
    } catch (e) {
      // Return -1 if unique constraint fails
      return -1;
    }
  }

  Future<List<Course>> getAllCourses() async {
    final db = await instance.database;
    final result = await db.query('courses', orderBy: 'gregorianDate ASC');
    return result.map((json) => Course.fromMap(json)).toList();
  }

  Future<int> updateCourseStatus(int id, String status) async {
    final db = await instance.database;
    return await db.update(
      'courses',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<bool> checkDateExists(String date) async {
    final db = await instance.database;
    final result = await db.query(
      'courses',
      where: 'gregorianDate = ?',
      whereArgs: [date],
    );
    return result.isNotEmpty;
  }
}
