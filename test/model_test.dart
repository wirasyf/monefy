import 'package:flutter_test/flutter_test.dart';
import 'package:monefy/models/transaction.dart';
import 'package:monefy/models/wallet.dart';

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
}
