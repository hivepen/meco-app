import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/nauta_account.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._internal();
  static Database? _database;

  AppDatabase._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'nauta_database');

    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await _createAccountsTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await db.execute('DROP TABLE IF EXISTS accounts');
        await _createAccountsTable(db);
      },
      onDowngrade: onDatabaseDowngradeDelete,
    );
  }

  Future<void> _createAccountsTable(Database db) async {
    await db.execute('''
      CREATE TABLE accounts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        domain TEXT NOT NULL,
        passwordEncrypted TEXT NOT NULL,
        lastUsed INTEGER NOT NULL,
        iconName TEXT NOT NULL,
        avatarColor INTEGER NOT NULL
      )
    ''');
  }

  Future<List<NautaAccount>> getAllAccounts() async {
    final db = await database;
    final maps = await db.query(
      'accounts',
      orderBy: 'lastUsed DESC',
    );
    return maps.map((map) => NautaAccount.fromMap(map)).toList();
  }

  Future<void> insertAccount(NautaAccount account) async {
    final db = await database;
    await db.insert(
      'accounts',
      account.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteAccountById(int id) async {
    final db = await database;
    await db.delete(
      'accounts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateLastUsed(int id, int timestamp) async {
    final db = await database;
    await db.update(
      'accounts',
      {'lastUsed': timestamp},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
