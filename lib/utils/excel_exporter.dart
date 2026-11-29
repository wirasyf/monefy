import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../models/wallet.dart';
import '../models/debt.dart';
import '../models/goal.dart';

class ExcelExporter {
  static Future<String?> exportToExcel(
    List<TransactionModel> transactions, {
    List<dynamic> wallets = const [],
    List<DebtModel> debts = const [],
    List<GoalModel> goals = const [],
  }) async {
    if (transactions.isEmpty && debts.isEmpty && goals.isEmpty) return null;

    var excel = Excel.createExcel();
    Sheet sheetObject = excel['Transactions'];
    excel.setDefaultSheet('Transactions');

    // Remove the default blank 'Sheet1' created by Excel.createExcel()
    // so viewers open directly to populated sheets
    if (excel.sheets.containsKey('Sheet1')) {
      excel.delete('Sheet1');
    }

    // Build wallet name lookup
    final Map<int, String> walletMap = {};
    for (var w in wallets) {
      if (w is WalletModel && w.id != null) {
        walletMap[w.id!] = w.name;
      }
    }

    // --- SHEET 1: TRANSACTIONS ---
    sheetObject.appendRow([
      'ID',
      'Date',
      'Type',
      'Category',
      'Wallet',
      'Amount',
      'Notes',
    ]);

    final dateFormat = DateFormat('yyyy-MM-dd HH:mm');
    for (var tx in transactions) {
      final walletName = tx.walletId != null ? (walletMap[tx.walletId!] ?? 'Wallet #${tx.walletId}') : '-';
      sheetObject.appendRow([
        tx.id.toString(),
        dateFormat.format(tx.date),
        tx.type,
        tx.category,
        walletName,
        tx.amount,
        tx.notes,
      ]);
    }

    // --- SHEET 2: DEBTS & LOANS ---
    if (debts.isNotEmpty) {
      Sheet debtSheet = excel['Debts & Loans'];
      debtSheet.appendRow([
        'ID',
        'Person Name',
        'Type',
        'Total Amount',
        'Paid Amount',
        'Remaining Amount',
        'Status',
        'Due Date',
        'Phone Number',
        'Notes',
      ]);

      final dateOnlyFormat = DateFormat('yyyy-MM-dd');
      for (var d in debts) {
        debtSheet.appendRow([
          d.id.toString(),
          d.personName,
          d.type,
          d.amount,
          d.paidAmount,
          d.remainingAmount,
          d.isPaid ? 'Lunas / Paid' : 'Belum Lunas / Unpaid',
          d.dueDate != null ? dateOnlyFormat.format(d.dueDate!) : '-',
          d.phoneNumber.isNotEmpty ? d.phoneNumber : '-',
          d.notes,
        ]);
      }
    }

    // --- SHEET 3: SAVINGS GOALS ---
    if (goals.isNotEmpty) {
      Sheet goalSheet = excel['Savings Goals'];
      goalSheet.appendRow([
        'ID',
        'Goal Title',
        'Target Amount',
        'Current Saved',
        'Progress (%)',
        'Target Date',
        'Notes',
      ]);

      final dateOnlyFormat = DateFormat('yyyy-MM-dd');
      for (var g in goals) {
        final progress = g.targetAmount > 0 ? (g.currentAmount / g.targetAmount * 100).toStringAsFixed(1) : '0';
        goalSheet.appendRow([
          g.id.toString(),
          g.title,
          g.targetAmount,
          g.currentAmount,
          '$progress%',
          g.targetDate != null ? dateOnlyFormat.format(g.targetDate!) : '-',
          g.notes,
        ]);
      }
    }

    // Save/encode workbook bytes
    var fileBytes = excel.save() ?? excel.encode();
    if (fileBytes != null) {
      final now = DateTime.now();
      final filename = 'ExpenseTracker_${DateFormat('yyyyMMdd_HHmmss').format(now)}.xlsx';

      // Save to temporary cache directory for reliable sharing
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/$filename');
      await file.writeAsBytes(fileBytes);

      // Also attempt to copy directly to public Download folder on Android if accessible
      try {
        final downloadDir = Directory('/storage/emulated/0/Download');
        if (await downloadDir.exists()) {
          final publicFile = File('${downloadDir.path}/$filename');
          await publicFile.writeAsBytes(fileBytes);
        }
      } catch (_) {
        // Fallback safely if scoped storage denies direct write
      }

      // Share with explicit XLSX MIME type so Android recognizes it as a spreadsheet
      await Share.shareXFiles(
        [
          XFile(
            file.path,
            mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            name: filename,
          ),
        ],
        text: 'Financial Records Export',
        subject: filename,
      );

      return file.path;
    }
    return null;
  }
}
