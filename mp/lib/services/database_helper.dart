import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('cancer_colony_v2.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';
    const realType = 'REAL NOT NULL';

    // 1. ตาราง Users
    await db.execute('''
CREATE TABLE users ( 
  id $idType, 
  full_name $textType,
  institution $textType,
  email $textType,
  password $textType
  )
''');

    // 2. ตาราง Projects (เก็บรายละเอียดงานวิจัยครบถ้วน)
    await db.execute('''
CREATE TABLE projects ( 
  id $idType, 
  user_id $intType,
  project_name $textType,
  drug_name $textType,
  cell_line $textType,
  concentration $textType,
  image_path $textType,
  colony_count $intType,
  avg_size $realType,
  created_at $textType
  )
''');
  }

  // --- User CRUD ---
  Future<int> registerUser(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('users', row);
  }

  Future<Map<String, dynamic>?> loginUser(String email, String password) async {
    final db = await instance.database;
    final maps = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    return maps.isNotEmpty ? maps.first : null;
  }

  // --- Project CRUD (Create, Read, Update, Delete) ---

  // 1. สร้างโปรเจกต์ใหม่
  Future<int> createProject(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('projects', row);
  }

  // 2. ดึงรายการโปรเจกต์ทั้งหมดของ User (สำหรับหน้า Home)
  Future<List<Map<String, dynamic>>> getUserProjects(int userId) async {
    final db = await instance.database;
    return await db.query(
      'projects',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
  }

  // 3. แก้ไขโปรเจกต์ (Update)
  Future<int> updateProject(Map<String, dynamic> row) async {
    final db = await instance.database;
    int id = row['id'];
    return await db.update(
      'projects',
      row,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // 4. ลบโปรเจกต์ (Delete)
  Future<int> deleteProject(int id) async {
    final db = await instance.database;
    return await db.delete(
      'projects',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}