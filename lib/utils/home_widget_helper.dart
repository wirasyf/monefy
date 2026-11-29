import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';

class HomeWidgetHelper {
  static const String appGroupId = 'com.wirawrr.monefy';
  static const String androidWidgetProvider = 'TransactionWidgetProvider';

  /// Syncs real total balance from SQLite Database into the Home Widget
  static Future<void> syncWidget() async {
    try {
      final wallets = await DatabaseHelper.instance.getWallets();
      final totalBalance = wallets.fold<double>(0.0, (sum, w) => sum + w.currentBalance);
      final currency = wallets.isNotEmpty ? wallets.first.currency : 'Rp';

      final formatter = NumberFormat.currency(
        locale: 'id_ID',
        symbol: '$currency ',
        decimalDigits: 0,
      );
      final formattedBalance = formatter.format(totalBalance);

      await HomeWidget.saveWidgetData<String>('total_balance', formattedBalance);
      await HomeWidget.updateWidget(
        name: androidWidgetProvider,
        androidName: androidWidgetProvider,
      );
      debugPrint('[HomeWidgetHelper] Synced total_balance: $formattedBalance');
    } catch (e) {
      // Safe fallback for testing or unsupported platforms
      debugPrint('[HomeWidgetHelper] Sync notice: $e');
    }
  }
}
