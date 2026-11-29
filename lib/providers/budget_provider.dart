import 'package:flutter/foundation.dart';
import '../models/budget.dart';
import '../models/transaction.dart';
import '../database/db_helper.dart';

class BudgetProvider with ChangeNotifier {
  List<BudgetModel> _budgets = [];

  List<BudgetModel> get budgets => _budgets;

  Future<void> fetchBudgets() async {
    _budgets = await DatabaseHelper.instance.readAllBudgets();
    notifyListeners();
  }

  Future<void> setBudget(String category, double amount) async {
    final budget = BudgetModel(category: category, amount: amount);
    await DatabaseHelper.instance.createOrUpdateBudget(budget);
    await fetchBudgets();
  }

  Future<void> deleteBudget(int id) async {
    await DatabaseHelper.instance.deleteBudget(id);
    _budgets.removeWhere((b) => b.id == id);
    notifyListeners();
  }

  /// Calculates total amount spent for a category in a given list of monthly transactions
  double getSpentForCategory(String category, List<TransactionModel> transactions) {
    return transactions
        .where((t) => t.type == 'Expense' && t.category.toLowerCase() == category.toLowerCase())
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  /// Total sum of all budgets
  double getTotalBudget() {
    return _budgets.fold(0.0, (sum, b) => sum + b.amount);
  }

  /// Total spent across all budgeted categories for the month
  double getTotalSpent(List<TransactionModel> transactions) {
    final budgetedCategories = _budgets.map((b) => b.category.toLowerCase()).toSet();
    return transactions
        .where((t) => t.type == 'Expense' && budgetedCategories.contains(t.category.toLowerCase()))
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  /// Calculate remaining days in the selected month
  int remainingDaysInMonth(DateTime month) {
    final now = DateTime.now();
    if (month.year == now.year && month.month == now.month) {
      final lastDay = DateTime(now.year, now.month + 1, 0).day;
      return (lastDay - now.day + 1).clamp(1, 31);
    } else if (month.isBefore(DateTime(now.year, now.month))) {
      return 1; // Past month
    } else {
      return DateTime(month.year, month.month + 1, 0).day; // Future month
    }
  }

  /// Safe to spend per day based on remaining amount
  double getSafeToSpendPerDay(double remaining, DateTime month) {
    if (remaining <= 0) return 0.0;
    final days = remainingDaysInMonth(month);
    return days > 0 ? (remaining / days) : 0.0;
  }
}
