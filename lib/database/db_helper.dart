import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import '../models/transaction.dart';
import '../models/wallet.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('transactions.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
      return await openDatabase(
        filePath,
        version: 2,
        onCreate: _createDB,
        onUpgrade: _onUpgrade,
      );
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
CREATE TABLE transactions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  date TEXT NOT NULL,
  type TEXT NOT NULL,
  category TEXT NOT NULL,
  amount REAL NOT NULL,
  notes TEXT NOT NULL,
  wallet_id INTEGER DEFAULT 1
)
''');
    await db.execute('''
CREATE TABLE categories (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  type TEXT NOT NULL
)
''');
    await db.execute('''
CREATE TABLE wallets (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  type TEXT NOT NULL,
  balance REAL DEFAULT 0.0
)
''');
    // Insert default categories
    final defaults = [
      {'name': 'Food', 'type': 'Expense'},
      {'name': 'Transport', 'type': 'Expense'},
      {'name': 'Entertainment', 'type': 'Expense'},
      {'name': 'Bills', 'type': 'Expense'},
      {'name': 'Other', 'type': 'Expense'},
      {'name': 'Salary', 'type': 'Income'},
      {'name': 'Gift', 'type': 'Income'},
      {'name': 'Investment', 'type': 'Income'},
      {'name': 'Other', 'type': 'Income'},
    ];
    for (var cat in defaults) {
      await db.insert('categories', cat);
    }

    // Insert default wallets
    final defaultWallets = [
      {'name': 'Tunai', 'type': 'Cash', 'balance': 0.0},
      {'name': 'Rekening Bank', 'type': 'Bank', 'balance': 0.0},
      {'name': 'E-Wallet', 'type': 'Digital', 'balance': 0.0},
    ];
    for (var wallet in defaultWallets) {
      await db.insert('wallets', wallet);
    }
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
CREATE TABLE wallets (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  type TEXT NOT NULL,
  balance REAL DEFAULT 0.0
)
''');
      final defaultWallets = [
        {'name': 'Tunai', 'type': 'Cash', 'balance': 0.0},
        {'name': 'Rekening Bank', 'type': 'Bank', 'balance': 0.0},
        {'name': 'E-Wallet', 'type': 'Digital', 'balance': 0.0},
      ];
      for (var wallet in defaultWallets) {
        await db.insert('wallets', wallet);
      }
      await db.execute('ALTER TABLE transactions ADD COLUMN wallet_id INTEGER DEFAULT 1');
    }
  }

  Future<TransactionModel> create(TransactionModel transaction) async {
    final db = await instance.database;
    final id = await db.insert('transactions', transaction.toMap());
    return TransactionModel(
      id: id,
      date: transaction.date,
      type: transaction.type,
      category: transaction.category,
      amount: transaction.amount,
      notes: transaction.notes,
      walletId: transaction.walletId,
    );
  }

  Future<List<TransactionModel>> readAllTransactions() async {
    final db = await instance.database;
    final result = await db.query('transactions', orderBy: 'date DESC');
    return result.map((json) => TransactionModel.fromMap(json)).toList();
  }

  Future<int> update(TransactionModel transaction) async {
    final db = await instance.database;
    return db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Category CRUD
  Future<List<String>> getCategories(String type) async {
    final db = await instance.database;
    final result = await db.query(
      'categories',
      where: 'type = ?',
      whereArgs: [type],
      orderBy: 'name ASC',
    );
    return result.map((row) => row['name'] as String).toList();
  }

  Future<void> addCategory(String name, String type) async {
    final db = await instance.database;
    await db.insert('categories', {'name': name, 'type': type});
  }

  Future<void> deleteCategory(String name, String type) async {
    final db = await instance.database;
    await db.delete(
      'categories',
      where: 'name = ? AND type = ?',
      whereArgs: [name, type],
    );
  }

  // Wallet CRUD
  Future<List<WalletModel>> getWallets() async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT 
        w.*,
        w.balance + IFNULL(SUM(CASE WHEN t.type = 'Income' THEN t.amount ELSE 0 END), 0) 
                  - IFNULL(SUM(CASE WHEN t.type = 'Expense' THEN t.amount ELSE 0 END), 0) as computed_balance
      FROM wallets w
      LEFT JOIN transactions t ON w.id = t.wallet_id
      GROUP BY w.id
      ORDER BY w.id ASC
    ''');
    
    return result.map((json) {
      final computedBalance = (json['computed_balance'] as num?)?.toDouble() ?? 0.0;
      return WalletModel.fromMap(json, computedBalance: computedBalance);
    }).toList();
  }

  Future<WalletModel> createWallet(WalletModel wallet) async {
    final db = await instance.database;
    final id = await db.insert('wallets', wallet.toMap());
    return WalletModel(
      id: id,
      name: wallet.name,
      type: wallet.type,
      balance: wallet.balance,
    );
  }

  Future<int> updateWallet(WalletModel wallet) async {
    final db = await instance.database;
    return await db.update(
      'wallets',
      wallet.toMap(),
      where: 'id = ?',
      whereArgs: [wallet.id],
    );
  }

  Future<int> deleteWallet(int id) async {
    final db = await instance.database;
    // Set wallet_id to 1 (Tunai) for transactions that used this deleted wallet
    await db.update('transactions', {'wallet_id': 1}, where: 'wallet_id = ?', whereArgs: [id]);
    return await db.delete(
      'wallets',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
