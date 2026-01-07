import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/contact.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final pathDB = join(dbPath, 'contacts.db');

    return openDatabase(
      pathDB,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE contacts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phoneNumber TEXT NOT NULL,
        photoPath TEXT,
        isSynced INTEGER DEFAULT 0,
        updatedAt INTEGER
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE contacts ADD COLUMN isSynced INTEGER DEFAULT 0');
      await db.execute('ALTER TABLE contacts ADD COLUMN updatedAt INTEGER');
    }
  }

  Future<int> insertContact(Contact c) async {
    final db = await database;
    // Force unsynced status for new items
    c.isSynced = 0;
    c.updatedAt = DateTime.now().millisecondsSinceEpoch;
    
    return db.insert(
      'contacts',
      c.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Contact>> getContacts() async {
    final db = await database;
    final maps = await db.query('contacts', orderBy: 'updatedAt DESC');
    return maps.map(Contact.fromMap).toList();
  }

  Future<Contact?> getContactById(int id) async {
    final db = await database;
    final maps = await db.query('contacts', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) return Contact.fromMap(maps.first);
    return null;
  }

  Future<List<Contact>> searchContacts(String keyword) async {
    final db = await database;
    final maps = await db.query(
      'contacts',
      where: 'name LIKE ? OR phoneNumber LIKE ?',
      whereArgs: ['%$keyword%', '%$keyword%'],
      orderBy: 'updatedAt DESC',
    );
    return maps.map(Contact.fromMap).toList();
  }

  Future<int> updateContact(Contact c) async {
    final db = await database;
    // Mark as unsynced when updated
    final data = c.toMap();
    data['isSynced'] = 0;
    data['updatedAt'] = DateTime.now().millisecondsSinceEpoch;

    return db.update(
      'contacts',
      data,
      where: 'id = ?',
      whereArgs: [c.id],
    );
  }

  Future<int> deleteContact(int id) async {
    final db = await database;
    return db.delete('contacts', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Contact>> getUnsyncedContacts() async {
    final db = await database;
    final maps = await db.query('contacts', where: 'isSynced = 0');
    return maps.map(Contact.fromMap).toList();
  }

  Future<void> markAsSynced(int id) async {
    final db = await database;
    await db.update('contacts', {'isSynced': 1}, where: 'id = ?', whereArgs: [id]);
  }
}