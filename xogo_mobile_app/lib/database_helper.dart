import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('profiles.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getApplicationDocumentsDirectory();
    final path = join(dbPath.path, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';

    await db.execute('''
CREATE TABLE profiles (
  id $idType,
  name $textType
)
''');
  }

  Future<int> createProfile(String name) async {
    final db = await instance.database;
    final json = {'name': name};
    final id = await db.insert('profiles', json);
    return id;
  }

  Future<List<String>> getProfiles() async {
    final db = await instance.database;
    final result = await db.query('profiles', columns: ['name']);
    List<String> names = result.map((json) => json['name'] as String).toList();
    return names;
  }

  Future<int> deleteProfile(String name) async {
    final db = await database;
    return await db.delete(
      'profiles',
      where: 'name = ?',
      whereArgs: [name],
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
