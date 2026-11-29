import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import '../models/transaction.dart';
import '../models/wallet.dart';
import '../models/budget.dart';
import '../models/goal.dart';
import '../models/debt.dart';
import '../models/recurring.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) return _database!;
    _database = await _initDB('transactions.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    Database db;
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
      db = await openDatabase(
        filePath,
        version: 3,
        onCreate: _createDB,
        onUpgrade: _onUpgrade,
      );
    } else {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, filePath);

      db = await openDatabase(
        path,
        version: 3,
        onCreate: _createDB,
        onUpgrade: _onUpgrade,
      );
    }

    // Auto-repair any schema inconsistencies or missing default data
    await _ensureSchema(db);
    return db;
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
  balance REAL DEFAULT 0.0,
  currency TEXT DEFAULT 'Rp'
)
''');
    await db.execute('''
CREATE TABLE budgets (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  category TEXT NOT NULL UNIQUE,
  amount REAL NOT NULL,
  period TEXT NOT NULL DEFAULT 'monthly'
)
''');
    await db.execute('''
CREATE TABLE goals (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  target_amount REAL NOT NULL,
  current_amount REAL DEFAULT 0.0,
  target_date TEXT,
  currency TEXT DEFAULT 'Rp',
  notes TEXT DEFAULT ''
)
''');
    await db.execute('''
CREATE TABLE debts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  person_name TEXT NOT NULL,
  amount REAL NOT NULL,
  paid_amount REAL DEFAULT 0.0,
  type TEXT NOT NULL,
  date TEXT NOT NULL,
  due_date TEXT,
  is_paid INTEGER DEFAULT 0,
  notes TEXT DEFAULT '',
  phone_number TEXT DEFAULT ''
)
''');
    await db.execute('''
CREATE TABLE recurring_transactions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  amount REAL NOT NULL,
  type TEXT NOT NULL,
  category TEXT NOT NULL,
  wallet_id INTEGER DEFAULT 1,
  frequency TEXT DEFAULT 'monthly',
  due_day INTEGER DEFAULT 1,
  next_due_date TEXT NOT NULL,
  is_active INTEGER DEFAULT 1,
  notes TEXT DEFAULT ''
)
''');
    await _seedDefaultCategories(db);
    await _seedDefaultWallets(db);
  }

  static Future<bool> _tableExists(Database db, String tableName) async {
    final res = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
      [tableName],
    );
    return res.isNotEmpty;
  }

  static Future<bool> _columnExists(Database db, String tableName, String columnName) async {
    if (!await _tableExists(db, tableName)) return false;
    final res = await db.rawQuery('PRAGMA table_info($tableName)');
    return res.any((col) => col['name'] == columnName);
  }

  static Future<void> _seedDefaultCategories(Database db) async {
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
  }

  static Future<void> _seedDefaultWallets(Database db) async {
    final defaultWallets = [
      {'name': 'Tunai', 'type': 'Cash', 'balance': 0.0, 'currency': 'Rp'},
      {'name': 'Rekening Bank', 'type': 'Bank', 'balance': 0.0, 'currency': 'Rp'},
      {'name': 'E-Wallet', 'type': 'Digital', 'balance': 0.0, 'currency': 'Rp'},
    ];
    for (var wallet in defaultWallets) {
      await db.insert('wallets', wallet);
    }
  }

  static Future<void> _ensureSchema(Database db) async {
    // 1. Transactions table
    if (!await _tableExists(db, 'transactions')) {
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
    } else {
      if (!await _columnExists(db, 'transactions', 'wallet_id')) {
        await db.execute('ALTER TABLE transactions ADD COLUMN wallet_id INTEGER DEFAULT 1');
      }
    }

    // 2. Categories table
    if (!await _tableExists(db, 'categories')) {
      await db.execute('''
CREATE TABLE categories (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  type TEXT NOT NULL
)
''');
      await _seedDefaultCategories(db);
    } else {
      final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM categories')) ?? 0;
      if (count == 0) {
        await _seedDefaultCategories(db);
      }
    }

    // 3. Wallets table
    if (!await _tableExists(db, 'wallets')) {
      await db.execute('''
CREATE TABLE wallets (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  type TEXT NOT NULL,
  balance REAL DEFAULT 0.0,
  currency TEXT DEFAULT 'Rp'
)
''');
      await _seedDefaultWallets(db);
    } else {
      if (!await _columnExists(db, 'wallets', 'currency')) {
        await db.execute("ALTER TABLE wallets ADD COLUMN currency TEXT DEFAULT 'Rp'");
      }
      final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM wallets')) ?? 0;
      if (count == 0) {
        await _seedDefaultWallets(db);
      }
    }

    // 4. Budgets table
    if (!await _tableExists(db, 'budgets')) {
      await db.execute('''
CREATE TABLE budgets (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  category TEXT NOT NULL UNIQUE,
  amount REAL NOT NULL,
  period TEXT NOT NULL DEFAULT 'monthly'
)
''');
    }

    // 5. Goals table
    if (!await _tableExists(db, 'goals')) {
      await db.execute('''
CREATE TABLE goals (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  target_amount REAL NOT NULL,
  current_amount REAL DEFAULT 0.0,
  target_date TEXT,
  currency TEXT DEFAULT 'Rp',
  notes TEXT DEFAULT ''
)
''');
    }

    // 6. Debts table
    if (!await _tableExists(db, 'debts')) {
      await db.execute('''
CREATE TABLE debts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  person_name TEXT NOT NULL,
  amount REAL NOT NULL,
  paid_amount REAL DEFAULT 0.0,
  type TEXT NOT NULL,
  date TEXT NOT NULL,
  due_date TEXT,
  is_paid INTEGER DEFAULT 0,
  notes TEXT DEFAULT '',
  phone_number TEXT DEFAULT ''
)
''');
    }

    // 7. Recurring transactions table
    if (!await _tableExists(db, 'recurring_transactions')) {
      await db.execute('''
CREATE TABLE recurring_transactions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  amount REAL NOT NULL,
  type TEXT NOT NULL,
  category TEXT NOT NULL,
  wallet_id INTEGER DEFAULT 1,
  frequency TEXT DEFAULT 'monthly',
  due_day INTEGER DEFAULT 1,
  next_due_date TEXT NOT NULL,
  is_active INTEGER DEFAULT 1,
  notes TEXT DEFAULT ''
)
''');
    }

    // 8. Ensure no NULL wallet_id exists
    await db.rawUpdate('UPDATE transactions SET wallet_id = 1 WHERE wallet_id IS NULL');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    await _ensureSchema(db);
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
      currency: wallet.currency,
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
    // Default wallet (ID 1) cannot be deleted
    if (id == 1) return 0;

    final db = await instance.database;
    // Find first available alternate wallet to reassign transactions
    final fallbackWallets = await db.query(
      'wallets',
      where: 'id != ?',
      whereArgs: [id],
      orderBy: 'id ASC',
      limit: 1,
    );
    final fallbackId = fallbackWallets.isNotEmpty ? (fallbackWallets.first['id'] as int) : 1;
    await db.update('transactions', {'wallet_id': fallbackId}, where: 'wallet_id = ?', whereArgs: [id]);
    return await db.delete(
      'wallets',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- BUDGET CRUD ---

  Future<BudgetModel> createOrUpdateBudget(BudgetModel budget) async {
    final db = await instance.database;
    final existing = await db.query(
      'budgets',
      where: 'category = ?',
      whereArgs: [budget.category],
    );
    if (existing.isNotEmpty) {
      final id = existing.first['id'] as int;
      final updated = budget.copyWith(id: id);
      await db.update('budgets', updated.toMap(), where: 'id = ?', whereArgs: [id]);
      return updated;
    } else {
      final id = await db.insert('budgets', budget.toMap());
      return budget.copyWith(id: id);
    }
  }

  Future<List<BudgetModel>> readAllBudgets() async {
    final db = await instance.database;
    final result = await db.query('budgets', orderBy: 'id ASC');
    return result.map((json) => BudgetModel.fromMap(json)).toList();
  }

  Future<int> deleteBudget(int id) async {
    final db = await instance.database;
    return await db.delete('budgets', where: 'id = ?', whereArgs: [id]);
  }

  // --- GOAL CRUD ---

  Future<GoalModel> createGoal(GoalModel goal) async {
    final db = await instance.database;
    final id = await db.insert('goals', goal.toMap());
    return goal.copyWith(id: id);
  }

  Future<List<GoalModel>> readAllGoals() async {
    final db = await instance.database;
    final result = await db.query('goals', orderBy: 'id ASC');
    return result.map((json) => GoalModel.fromMap(json)).toList();
  }

  Future<int> updateGoal(GoalModel goal) async {
    final db = await instance.database;
    return await db.update('goals', goal.toMap(), where: 'id = ?', whereArgs: [goal.id]);
  }

  Future<int> deleteGoal(int id) async {
    final db = await instance.database;
    return await db.delete('goals', where: 'id = ?', whereArgs: [id]);
  }

  // --- DEBT CRUD ---

  Future<DebtModel> createDebt(DebtModel debt) async {
    final db = await instance.database;
    final id = await db.insert('debts', debt.toMap());
    return debt.copyWith(id: id);
  }

  Future<List<DebtModel>> readAllDebts() async {
    final db = await instance.database;
    final result = await db.query('debts', orderBy: 'date DESC');
    return result.map((json) => DebtModel.fromMap(json)).toList();
  }

  Future<int> updateDebt(DebtModel debt) async {
    final db = await instance.database;
    return await db.update('debts', debt.toMap(), where: 'id = ?', whereArgs: [debt.id]);
  }

  Future<int> deleteDebt(int id) async {
    final db = await instance.database;
    return await db.delete('debts', where: 'id = ?', whereArgs: [id]);
  }

  // --- RECURRING CRUD ---

  Future<RecurringModel> createRecurring(RecurringModel rec) async {
    final db = await instance.database;
    final id = await db.insert('recurring_transactions', rec.toMap());
    return rec.copyWith(id: id);
  }

  Future<List<RecurringModel>> readAllRecurring() async {
    final db = await instance.database;
    final result = await db.query('recurring_transactions', orderBy: 'due_day ASC');
    return result.map((json) => RecurringModel.fromMap(json)).toList();
  }

  Future<int> updateRecurring(RecurringModel rec) async {
    final db = await instance.database;
    return await db.update('recurring_transactions', rec.toMap(), where: 'id = ?', whereArgs: [rec.id]);
  }

  Future<int> deleteRecurring(int id) async {
    final db = await instance.database;
    return await db.delete('recurring_transactions', where: 'id = ?', whereArgs: [id]);
  }

  /// Checkpoint WAL to guarantee all data is committed to transactions.db
  Future<void> checkpointWal() async {
    try {
      final db = await instance.database;
      await db.rawQuery('PRAGMA wal_checkpoint(FULL)');
    } catch (_) {}
  }

  /// Run integrity check and schema verification (useful after restore)
  Future<void> ensureDatabaseIntegrity() async {
    final db = await instance.database;
    await _ensureSchema(db);
  }

  /// Close the current database connection and clear the cached instance.
  /// This forces the next access to re-open the database, which is required
  /// after a file-level restore (the old connection reads stale data).
  Future<void> resetDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
