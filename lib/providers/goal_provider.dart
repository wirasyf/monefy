import 'package:flutter/foundation.dart';
import '../models/goal.dart';
import '../database/db_helper.dart';

class GoalProvider with ChangeNotifier {
  List<GoalModel> _goals = [];

  List<GoalModel> get goals => _goals;

  Future<void> fetchGoals() async {
    _goals = await DatabaseHelper.instance.readAllGoals();
    notifyListeners();
  }

  Future<void> addGoal(GoalModel goal) async {
    final created = await DatabaseHelper.instance.createGoal(goal);
    _goals.add(created);
    notifyListeners();
  }

  Future<void> updateGoal(GoalModel goal) async {
    await DatabaseHelper.instance.updateGoal(goal);
    final idx = _goals.indexWhere((g) => g.id == goal.id);
    if (idx != -1) {
      _goals[idx] = goal;
      notifyListeners();
    }
  }

  Future<void> deleteGoal(int id) async {
    await DatabaseHelper.instance.deleteGoal(id);
    _goals.removeWhere((g) => g.id == id);
    notifyListeners();
  }

  Future<void> depositToGoal(int goalId, double amount) async {
    final idx = _goals.indexWhere((g) => g.id == goalId);
    if (idx != -1) {
      final updated = _goals[idx].copyWith(
        currentAmount: _goals[idx].currentAmount + amount,
      );
      await updateGoal(updated);
    }
  }

  Future<void> withdrawFromGoal(int goalId, double amount) async {
    final idx = _goals.indexWhere((g) => g.id == goalId);
    if (idx != -1) {
      final newAmount = (_goals[idx].currentAmount - amount).clamp(0.0, double.infinity);
      final updated = _goals[idx].copyWith(currentAmount: newAmount);
      await updateGoal(updated);
    }
  }

  double get totalTargetAmount => _goals.fold(0.0, (sum, g) => sum + g.targetAmount);
  double get totalSavedAmount => _goals.fold(0.0, (sum, g) => sum + g.currentAmount);
}
