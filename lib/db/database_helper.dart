import 'package:sqflite/sqflite.dart' as sql;
import 'package:path/path.dart';
import '../models/budget.dart';
import '../models/category.dart';
import '../models/transaction.dart';

class DatabaseHelper {
  // Singleton
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static DatabaseHelper get instance => _instance;

  static sql.Database? _database;

  // Increment version if schema changes
  static const int _dbVersion = 2;

  Future<sql.Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('finance.db');
    return _database!;
  }

  Future<sql.Database> _initDB(String filePath) async {
    final dbPath = await sql.getDatabasesPath();
    final path = join(dbPath, filePath);

    return await sql.openDatabase(
      path,
      version: _dbVersion,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  // Create tables
  Future _createDB(sql.Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS transactions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        amount REAL,
        type TEXT,
        category_id INTEGER,
        date TEXT,
        recurring INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS budgets(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id INTEGER,
        amount REAL,
        month INTEGER,
        year INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS categories(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        type TEXT,
        icon_code INTEGER
      )
    ''');
  }

  // Handle DB version upgrades
  Future _upgradeDB(sql.Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Version 2 adds categories table if missing
      await db.execute('''
        CREATE TABLE IF NOT EXISTS categories(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          type TEXT,
          icon_code INTEGER
        )
      ''');
    }
  }

  // ------------------- CATEGORY METHODS -------------------

  Future<int> insertCategory(Category category) async {
    final db = await database;
    return await db.insert('categories', category.toMap());
  }

  Future<List<Category>> getCategories(String type) async {
    final db = await database;
    final maps =
    await db.query('categories', where: 'type = ?', whereArgs: [type]);
    return maps.map((e) => Category.fromMap(e)).toList();
  }

  Future<void> deleteCategory(int id) async {
    final db = await database;
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // ------------------- TRANSACTION METHODS -------------------

  Future<void> insertTransaction(Transaction tx) async {
    final db = await database;
    await db.insert(
      'transactions',
      tx.toMap(), // now includes categoryId
      conflictAlgorithm: sql.ConflictAlgorithm.replace,
    );
  }


  Future<List<Transaction>> getTransactions() async {
    final db = await database;
    //final result = await db.query('transactions', orderBy: 'date DESC');
    final result = await db.query('transactions');
    print("DB query result: $result");

    return result.map((map) => Transaction.fromMap(map)).toList();
  }

  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  // ------------------- BUDGET METHODS -------------------

  Future<int> insertBudget(Budget budget) async {
    final db = await database;
    return await db.insert('budgets', budget.toMap());
  }

  Future<List<Map<String, dynamic>>> getBudgets(int month, int year) async {
    final db = await database;
    return await db.query('budgets',
        where: 'month=? AND year=?', whereArgs: [month, year]);
  }

  Future<int> updateBudget(Budget budget) async {
    final db = await database;
    return await db.update('budgets', budget.toMap(),
        where: 'id=?', whereArgs: [budget.id]);
  }

  Future<int> deleteBudget(int id) async {
    final db = await database;
    return await db.delete('budgets', where: 'id=?', whereArgs: [id]);
  }
}
