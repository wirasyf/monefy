import 'package:flutter/foundation.dart';
import '../models/recurring.dart';
import '../models/transaction.dart';
import '../database/db_helper.dart';
import 'transaction_provider.dart';

class RecurringProvider with ChangeNotifier {
  List<RecurringModel> _recurringList = [];

  List<RecurringModel> get recurringList => _recurringList;

  List<RecurringModel> get dueRecurringList {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _recurringList.where((r) {
      if (!r.isActive) return false;
      final due = DateTime(r.nextDueDate.year, r.nextDueDate.month, r.nextDueDate.day);
      return !due.isAfter(today);
    }).toList();
  }

  double get monthlyCommitment {
    return _recurringList.where((r) => r.isActive && r.type == 'Expense').fold(0.0, (sum, r) {
      if (r.frequency == 'yearly') return sum + (r.amount / 12);
      if (r.frequency == 'weekly') return sum + (r.amount * 4);
      return sum + r.amount;
    });
  }

  Future<void> fetchRecurring() async {
    _recurringList = await DatabaseHelper.instance.readAllRecurring();
    notifyListeners();
  }

  Future<void> addRecurring(RecurringModel item) async {
    final created = await DatabaseHelper.instance.createRecurring(item);
    _recurringList.add(created);
    notifyListeners();
  }

  Future<void> updateRecurring(RecurringModel item) async {
    await DatabaseHelper.instance.updateRecurring(item);
    final idx = _recurringList.indexWhere((r) => r.id == item.id);
    if (idx != -1) {
      _recurringList[idx] = item;
      notifyListeners();
    }
  }

  Future<void> deleteRecurring(int id) async {
    await DatabaseHelper.instance.deleteRecurring(id);
    _recurringList.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  Future<void> toggleActive(int id) async {
    final idx = _recurringList.indexWhere((r) => r.id == id);
    if (idx != -1) {
      final updated = _recurringList[idx].copyWith(isActive: !_recurringList[idx].isActive);
      await updateRecurring(updated);
    }
  }

  /// Manually or automatically post a recurring transaction to the general transaction ledger
  Future<void> postTransaction(RecurringModel item, TransactionProvider txProvider) async {
    final tx = TransactionModel(
      date: DateTime.now(),
      type: item.type,
      category: item.category,
      amount: item.amount,
      notes: '[Recurring] ${item.title}${item.notes.isNotEmpty ? ' • ${item.notes}' : ''}',
      walletId: item.walletId,
    );
    await txProvider.addTransaction(tx);

    // Calculate next due date
    DateTime nextDate;
    if (item.frequency == 'yearly') {
      nextDate = DateTime(item.nextDueDate.year + 1, item.nextDueDate.month, item.nextDueDate.day);
    } else if (item.frequency == 'weekly') {
      nextDate = item.nextDueDate.add(const Duration(days: 7));
    } else {
      nextDate = DateTime(item.nextDueDate.year, item.nextDueDate.month + 1, item.dueDay);
    }

    final updated = item.copyWith(nextDueDate: nextDate);
    await updateRecurring(updated);
  }
}
