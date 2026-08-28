import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';

class ExcelExporter {
  static Future<void> exportToExcel(List<TransactionModel> transactions) async {
    var excel = Excel.createExcel();
    Sheet sheetObject = excel['Transactions'];
    excel.setDefaultSheet('Transactions');

    // Headers
    sheetObject.appendRow([
      'ID',
      'Date',
      'Type',
      'Category',
      'Amount',
      'Notes',
    ]);

    // Data
    final dateFormat = DateFormat('yyyy-MM-dd');
    for (var tx in transactions) {
      sheetObject.appendRow([
        tx.id.toString(),
        dateFormat.format(tx.date),
        tx.type,
        tx.category,
        tx.amount,
        tx.notes,
      ]);
    }

    // Save
    var fileBytes = excel.save();
    if (fileBytes != null) {
      final directory = await getApplicationDocumentsDirectory();
      final now = DateTime.now();
      final filename = 'ExpenseTracker_${DateFormat('yyyyMMdd_HHmmss').format(now)}.xlsx';
      final file = File('${directory.path}/$filename');

      await file.writeAsBytes(fileBytes);
      
      // Share or save
      await Share.shareXFiles([XFile(file.path)], text: 'Financial Records Export');
    }
  }
}
