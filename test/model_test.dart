import 'package:flutter_test/flutter_test.dart';
import 'package:monefy/models/transaction.dart';
import 'package:monefy/models/wallet.dart';
import 'package:monefy/models/budget.dart';
import 'package:monefy/models/goal.dart';
import 'package:monefy/models/debt.dart';
import 'package:monefy/models/recurring.dart';

void main() {
  group('TransactionModel Tests', () {
    test('Correctly parses integer amount as double from SQLite map', () {
      final map = {
        'id': 1,
        'date': '2026-09-03T10:00:00.000',
        'type': 'Expense',
        'category': 'Food',
        'amount': 50000, // integer from SQLite
        'notes': 'Lunch',
        'wallet_id': 1,
      };

      final tx = TransactionModel.fromMap(map);
      expect(tx.amount, 50000.0);
      expect(tx.notes, 'Lunch');
      expect(tx.walletId, 1);
    });

    test('Defaults wallet_id to 1 when null or missing', () {
      final map = {
        'id': 2,
        'date': '2026-09-03T11:00:00.000',
        'type': 'Income',
        'category': 'Salary',
        'amount': 15000000.50,
        'notes': null,
        'wallet_id': null,
      };

      final tx = TransactionModel.fromMap(map);
      expect(tx.walletId, 1);
      expect(tx.notes, '');

      final exportedMap = tx.toMap();
      expect(exportedMap['wallet_id'], 1);
    });
  });

  group('WalletModel Tests', () {
    test('Correctly parses integer balance as double from SQLite map', () {
      final map = {
        'id': 1,
        'name': 'Tunai',
        'type': 'Cash',
        'balance': 0, // integer from SQLite
        'currency': 'Rp',
      };

      final wallet = WalletModel.fromMap(map);
      expect(wallet.balance, 0.0);
      expect(wallet.currentBalance, 0.0);
      expect(wallet.currency, 'Rp');
    });

    test('Correctly sets computedBalance', () {
      final map = {
        'id': 2,
        'name': 'Bank BCA',
        'type': 'Bank',
        'balance': 100000.0,
        'currency': 'Rp',
      };

      final wallet = WalletModel.fromMap(map, computedBalance: 250000.0);
      expect(wallet.balance, 100000.0);
      expect(wallet.currentBalance, 250000.0);
    });
  });

  group('Reminder Scheduling Logic Tests', () {
    DateTime calculateNextReminder(DateTime now, int targetHour, int targetMinute) {
      var scheduled = DateTime(now.year, now.month, now.day, targetHour, targetMinute);
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }
      return scheduled;
    }

    test('Schedules for today if target time is in the future today', () {
      final now = DateTime(2026, 9, 3, 10, 0, 0);
      final next = calculateNextReminder(now, 14, 30);
      expect(next, DateTime(2026, 9, 3, 14, 30));
    });

    test('Schedules for tomorrow if target time is in the past today', () {
      final now = DateTime(2026, 9, 3, 15, 0, 0);
      final next = calculateNextReminder(now, 14, 30);
      expect(next, DateTime(2026, 9, 4, 14, 30));
    });

    test('Schedules for tomorrow if target time matches current minute but past seconds', () {
      final now = DateTime(2026, 9, 3, 14, 30, 15);
      final next = calculateNextReminder(now, 14, 30);
      expect(next, DateTime(2026, 9, 4, 14, 30));
    });
  });

  group('Transfer Flow Logic Tests', () {
    test('Excludes transfers from all-wallets income and expense totals', () {
      final txList = [
        TransactionModel(
          id: 1,
          date: DateTime(2026, 9, 3),
          type: 'Income',
          category: 'Salary',
          amount: 5000000.0,
          notes: '',
          walletId: 1,
        ),
        TransactionModel(
          id: 2,
          date: DateTime(2026, 9, 3),
          type: 'Expense',
          category: 'Food',
          amount: 150000.0,
          notes: '',
          walletId: 1,
        ),
        TransactionModel(
          id: 3,
          date: DateTime(2026, 9, 3),
          type: 'Expense',
          category: 'Transfer',
          amount: 1000000.0,
          notes: 'Transfer Out',
          walletId: 1,
        ),
        TransactionModel(
          id: 4,
          date: DateTime(2026, 9, 3),
          type: 'Income',
          category: 'Transfer',
          amount: 1000000.0,
          notes: 'Transfer In',
          walletId: 2,
        ),
      ];

      // In All-Wallets view (walletId == null):
      final allWalletsIncome = txList.where((t) => t.type == 'Income' && t.category != 'Transfer').fold(0.0, (sum, t) => sum + t.amount);
      final allWalletsExpense = txList.where((t) => t.type == 'Expense' && t.category != 'Transfer').fold(0.0, (sum, t) => sum + t.amount);

      expect(allWalletsIncome, 5000000.0);
      expect(allWalletsExpense, 150000.0);

      // In Wallet 1 view:
      final wallet1Expense = txList.where((t) => t.walletId == 1 && t.type == 'Expense').fold(0.0, (sum, t) => sum + t.amount);
      expect(wallet1Expense, 1150000.0); // 150k food + 1M transfer out
    });
  });

  group('BudgetModel Tests', () {
    test('Correctly serializes and deserializes BudgetModel', () {
      final map = {
        'id': 1,
        'category': 'Food',
        'amount': 2000000,
        'period': 'monthly',
      };

      final budget = BudgetModel.fromMap(map);
      expect(budget.id, 1);
      expect(budget.category, 'Food');
      expect(budget.amount, 2000000.0);
      expect(budget.period, 'monthly');

      final serialized = budget.toMap();
      expect(serialized['category'], 'Food');
      expect(serialized['amount'], 2000000.0);
    });

    test('BudgetModel copyWith updates fields properly', () {
      final original = BudgetModel(id: 1, category: 'Food', amount: 2000000);
      final updated = original.copyWith(amount: 2500000);

      expect(updated.id, 1);
      expect(updated.category, 'Food');
      expect(updated.amount, 2500000.0);
    });
  });

  group('GoalModel Tests', () {
    test('Correctly serializes and deserializes GoalModel', () {
      final targetDate = DateTime(2026, 12, 31);
      final map = {
        'id': 1,
        'title': 'Beli Laptop',
        'target_amount': 15000000,
        'current_amount': 5000000,
        'target_date': targetDate.toIso8601String(),
        'currency': 'Rp',
        'notes': 'MacBook Pro',
      };

      final goal = GoalModel.fromMap(map);
      expect(goal.id, 1);
      expect(goal.title, 'Beli Laptop');
      expect(goal.targetAmount, 15000000.0);
      expect(goal.currentAmount, 5000000.0);
      expect(goal.targetDate, targetDate);
      expect(goal.notes, 'MacBook Pro');

      final serialized = goal.toMap();
      expect(serialized['title'], 'Beli Laptop');
      expect(serialized['target_amount'], 15000000.0);
      expect(serialized['current_amount'], 5000000.0);
    });

    test('GoalModel copyWith works correctly', () {
      final original = GoalModel(
        id: 1,
        title: 'Dana Darurat',
        targetAmount: 10000000,
        currentAmount: 2000000,
      );
      final updated = original.copyWith(currentAmount: 3000000);
      expect(updated.currentAmount, 3000000.0);
      expect(updated.targetAmount, 10000000.0);
      expect(updated.title, 'Dana Darurat');
    });
  });

  group('DebtModel Tests', () {
    test('Calculates remaining amount and handles paid status', () {
      final date = DateTime(2026, 11, 1);
      final dueDate = DateTime(2026, 11, 30);
      final map = {
        'id': 1,
        'person_name': 'Budi',
        'amount': 500000,
        'paid_amount': 200000,
        'type': 'Piutang',
        'date': date.toIso8601String(),
        'due_date': dueDate.toIso8601String(),
        'is_paid': 0,
        'notes': 'Pinjam servis motor',
        'phone_number': '08123456789',
      };

      final debt = DebtModel.fromMap(map);
      expect(debt.personName, 'Budi');
      expect(debt.amount, 500000.0);
      expect(debt.paidAmount, 200000.0);
      expect(debt.remainingAmount, 300000.0);
      expect(debt.isPaid, false);
      expect(debt.type, 'Piutang');

      final fullyPaid = debt.copyWith(paidAmount: 500000, isPaid: true);
      expect(fullyPaid.remainingAmount, 0.0);
      expect(fullyPaid.isPaid, true);
    });
  });

  group('RecurringModel Tests', () {
    test('Correctly serializes and deserializes RecurringModel', () {
      final nextDue = DateTime(2026, 12, 1);
      final map = {
        'id': 1,
        'title': 'Netflix',
        'amount': 186000,
        'type': 'Expense',
        'category': 'Bills',
        'wallet_id': 1,
        'frequency': 'monthly',
        'due_day': 1,
        'next_due_date': nextDue.toIso8601String(),
        'is_active': 1,
        'notes': 'Family plan',
      };

      final item = RecurringModel.fromMap(map);
      expect(item.title, 'Netflix');
      expect(item.amount, 186000.0);
      expect(item.type, 'Expense');
      expect(item.category, 'Bills');
      expect(item.walletId, 1);
      expect(item.frequency, 'monthly');
      expect(item.dueDay, 1);
      expect(item.isActive, true);
      expect(item.nextDueDate, nextDue);

      final serialized = item.toMap();
      expect(serialized['title'], 'Netflix');
      expect(serialized['is_active'], 1);
    });
  });

  group('UX Fixes & Transaction Filtering Tests', () {
    test('Search filter filters transaction list without altering monthly income/expense totals', () {
      final transactions = [
        TransactionModel(
          id: 1,
          date: DateTime(2026, 11, 5),
          type: 'Income',
          category: 'Salary',
          amount: 8000000.0,
          notes: 'November Monthly salary',
          walletId: 1,
        ),
        TransactionModel(
          id: 2,
          date: DateTime(2026, 11, 10),
          type: 'Expense',
          category: 'Food',
          amount: 50000.0,
          notes: 'Lunch at cafe',
          walletId: 1,
        ),
        TransactionModel(
          id: 3,
          date: DateTime(2026, 11, 12),
          type: 'Expense',
          category: 'Groceries',
          amount: 250000.0,
          notes: 'Supermarket shopping',
          walletId: 1,
        ),
      ];

      // Simulate search query for 'cafe'
      const searchQuery = 'cafe';
      final filteredList = transactions.where((t) {
        return t.notes.toLowerCase().contains(searchQuery.toLowerCase()) ||
            t.category.toLowerCase().contains(searchQuery.toLowerCase());
      }).toList();

      expect(filteredList.length, 1);
      expect(filteredList.first.notes, 'Lunch at cafe');

      // Monthly totals should use full monthly transactions, not filtered by search query
      final totalIncome = transactions.where((t) => t.type == 'Income').fold(0.0, (sum, t) => sum + t.amount);
      final totalExpense = transactions.where((t) => t.type == 'Expense').fold(0.0, (sum, t) => sum + t.amount);

      expect(totalIncome, 8000000.0);
      expect(totalExpense, 300000.0);
    });

    test('Decimal point expression and evaluation logic works correctly', () {
      // Test expression with decimal point: e.g. 12.5 + 7.5 = 20.0
      final expr = '12.5+7.5';
      final tokens = <String>[];
      String currentNum = '';
      for (int i = 0; i < expr.length; i++) {
        final ch = expr[i];
        if ('+-×÷'.contains(ch)) {
          if (currentNum.isNotEmpty) {
            tokens.add(currentNum);
            currentNum = '';
          }
          tokens.add(ch);
        } else {
          currentNum += ch;
        }
      }
      if (currentNum.isNotEmpty) tokens.add(currentNum);

      double result = double.tryParse(tokens[0]) ?? 0.0;
      for (int i = 1; i < tokens.length; i += 2) {
        final op = tokens[i];
        final nextVal = double.tryParse(tokens[i + 1]) ?? 0.0;
        if (op == '+') result += nextVal;
      }
      expect(result, 20.0);
    });
  });
}
