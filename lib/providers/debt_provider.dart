import 'package:flutter/foundation.dart';
import '../models/debt.dart';
import '../database/db_helper.dart';

class DebtProvider with ChangeNotifier {
  List<DebtModel> _debts = [];

  List<DebtModel> get debts => _debts;

  List<DebtModel> get piutangList => _debts.where((d) => d.type == 'Piutang').toList();
  List<DebtModel> get hutangList => _debts.where((d) => d.type == 'Hutang').toList();

  double get totalPiutang => piutangList.where((d) => !d.isPaid).fold(0.0, (sum, d) => sum + d.remainingAmount);
  double get totalHutang => hutangList.where((d) => !d.isPaid).fold(0.0, (sum, d) => sum + d.remainingAmount);

  Future<void> fetchDebts() async {
    _debts = await DatabaseHelper.instance.readAllDebts();
    notifyListeners();
  }

  Future<void> addDebt(DebtModel debt) async {
    final created = await DatabaseHelper.instance.createDebt(debt);
    _debts.insert(0, created);
    notifyListeners();
  }

  Future<void> updateDebt(DebtModel debt) async {
    await DatabaseHelper.instance.updateDebt(debt);
    final idx = _debts.indexWhere((d) => d.id == debt.id);
    if (idx != -1) {
      _debts[idx] = debt;
      notifyListeners();
    }
  }

  Future<void> deleteDebt(int id) async {
    await DatabaseHelper.instance.deleteDebt(id);
    _debts.removeWhere((d) => d.id == id);
    notifyListeners();
  }

  Future<void> recordPayment(int id, double payment) async {
    final idx = _debts.indexWhere((d) => d.id == id);
    if (idx != -1) {
      final d = _debts[idx];
      final newPaid = d.paidAmount + payment;
      final isNowPaid = newPaid >= d.amount;
      final updated = d.copyWith(
        paidAmount: newPaid,
        isPaid: isNowPaid,
      );
      await updateDebt(updated);
    }
  }

  Future<void> togglePaidStatus(int id) async {
    final idx = _debts.indexWhere((d) => d.id == id);
    if (idx != -1) {
      final d = _debts[idx];
      final newStatus = !d.isPaid;
      final updated = d.copyWith(
        isPaid: newStatus,
        paidAmount: newStatus ? d.amount : 0.0,
      );
      await updateDebt(updated);
    }
  }
}
