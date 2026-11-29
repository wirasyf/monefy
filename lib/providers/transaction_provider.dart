import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../database/db_helper.dart';
import '../utils/excel_exporter.dart';
import '../utils/home_widget_helper.dart';

class TransactionProvider with ChangeNotifier {
  List<TransactionModel> _allTransactions = [];
  DateTime _selectedMonth = DateTime.now();
  String _searchQuery = '';
  int? _selectedWalletId;

  DateTime get selectedMonth => _selectedMonth;
  String get searchQuery => _searchQuery;
  int? get selectedWalletId => _selectedWalletId;

  List<TransactionModel> get transactions {
    return _allTransactions.where((t) {
      final matchesMonth = t.date.year == _selectedMonth.year && t.date.month == _selectedMonth.month;
      final matchesWallet = _selectedWalletId == null || t.walletId == _selectedWalletId;
      final matchesSearch = _searchQuery.isEmpty || 
          t.notes.toLowerCase().contains(_searchQuery.toLowerCase()) || 
          t.category.toLowerCase().contains(_searchQuery.toLowerCase());
          
      return matchesMonth && matchesWallet && matchesSearch;
    }).toList();
  }

  /// Monthly transactions filtered by month + wallet only — NOT by search query.
  /// Used for summary totals so search doesn't mutate income/expense cards.
  List<TransactionModel> get monthlyTransactions {
    return _allTransactions.where((t) {
      final matchesMonth = t.date.year == _selectedMonth.year && t.date.month == _selectedMonth.month;
      final matchesWallet = _selectedWalletId == null || t.walletId == _selectedWalletId;
      return matchesMonth && matchesWallet;
    }).toList();
  }

  double get totalIncome {
    return monthlyTransactions.where((t) {
      if (t.type != 'Income') return false;
      // In all-wallets view, exclude internal transfers so income is not inflated
      if (_selectedWalletId == null && t.category == 'Transfer') return false;
      return true;
    }).fold(0.0, (sum, item) => sum + item.amount);
  }

  double get totalExpense {
    return monthlyTransactions.where((t) {
      if (t.type != 'Expense') return false;
      // In all-wallets view, exclude internal transfers so expense is not inflated
      if (_selectedWalletId == null && t.category == 'Transfer') return false;
      return true;
    }).fold(0.0, (sum, item) => sum + item.amount);
  }

  double get balance => totalIncome - totalExpense;
  double get monthlyCashflow => totalIncome - totalExpense;

  void previousMonth() {
    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    notifyListeners();
  }

  void nextMonth() {
    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setWalletFilter(int? walletId) {
    _selectedWalletId = walletId;
    notifyListeners();
  }

  Future<void> fetchTransactions() async {
    _allTransactions = await DatabaseHelper.instance.readAllTransactions();
    notifyListeners();
    HomeWidgetHelper.syncWidget();
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    final newTransaction = await DatabaseHelper.instance.create(transaction);
    _allTransactions.insert(0, newTransaction);
    // Sort just to be safe
    _allTransactions.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
    HomeWidgetHelper.syncWidget();
  }

  Future<void> processTransfer({
    required int fromWalletId,
    required int toWalletId,
    required double amount,
    required DateTime date,
    required String notes,
  }) async {
    // 1. Expense from source wallet
    final expenseTx = TransactionModel(
      date: date,
      type: 'Expense',
      category: 'Transfer',
      amount: amount,
      notes: notes.isEmpty ? 'Transfer Out' : notes,
      walletId: fromWalletId,
    );
    await addTransaction(expenseTx);

    // 2. Income to destination wallet
    final incomeTx = TransactionModel(
      date: date,
      type: 'Income',
      category: 'Transfer',
      amount: amount,
      notes: notes.isEmpty ? 'Transfer In' : notes,
      walletId: toWalletId,
    );
    await addTransaction(incomeTx);
  }

  Future<void> deleteTransaction(int id) async {
    final txIndex = _allTransactions.indexWhere((t) => t.id == id);
    if (txIndex != -1) {
      final tx = _allTransactions[txIndex];
      // If deleting a transfer transaction, also delete its counterpart
      if (tx.category == 'Transfer') {
        final pairIndex = _allTransactions.indexWhere((t) =>
            t.id != tx.id &&
            t.category == 'Transfer' &&
            t.amount == tx.amount &&
            t.type != tx.type &&
            t.date.difference(tx.date).inMinutes.abs() <= 1);
        if (pairIndex != -1) {
          final pair = _allTransactions[pairIndex];
          if (pair.id != null) {
            await DatabaseHelper.instance.delete(pair.id!);
            _allTransactions.removeWhere((t) => t.id == pair.id);
          }
        }
      }
    }

    await DatabaseHelper.instance.delete(id);
    _allTransactions.removeWhere((t) => t.id == id);
    notifyListeners();
    HomeWidgetHelper.syncWidget();
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    await DatabaseHelper.instance.update(transaction);
    final index = _allTransactions.indexWhere((t) => t.id == transaction.id);
    if (index != -1) {
      _allTransactions[index] = transaction;
      _allTransactions.sort((a, b) => b.date.compareTo(a.date));
      notifyListeners();
      HomeWidgetHelper.syncWidget();
    }
  }

  Future<String?> exportToExcel({List<dynamic> wallets = const []}) async {
    // If in-memory transactions are empty, fetch from database first
    if (_allTransactions.isEmpty) {
      _allTransactions = await DatabaseHelper.instance.readAllTransactions();
    }

    final debts = await DatabaseHelper.instance.readAllDebts();
    final goals = await DatabaseHelper.instance.readAllGoals();

    if (_allTransactions.isEmpty && debts.isEmpty && goals.isEmpty) {
      return 'No transactions available to export';
    }

    try {
      final path = await ExcelExporter.exportToExcel(
        _allTransactions,
        wallets: wallets,
        debts: debts,
        goals: goals,
      );
      if (path == null) {
        return 'Failed to export Excel';
      }
      return null; // success
    } catch (e) {
      return e.toString();
    }
  }

  // Category management
  Future<List<String>> getCategories(String type) async {
    return await DatabaseHelper.instance.getCategories(type);
  }

  Future<void> addCategory(String name, String type) async {
    await DatabaseHelper.instance.addCategory(name, type);
  }

  Future<void> deleteCategory(String name, String type) async {
    await DatabaseHelper.instance.deleteCategory(name, type);
  }
}
