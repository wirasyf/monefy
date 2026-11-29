import 'package:flutter/material.dart';
import '../models/wallet.dart';
import '../database/db_helper.dart';
import '../utils/home_widget_helper.dart';

class WalletProvider with ChangeNotifier {
  List<WalletModel> _wallets = [];
  bool _isLoading = false;

  List<WalletModel> get wallets => _wallets;
  bool get isLoading => _isLoading;

  Future<void> fetchWallets() async {
    _isLoading = true;
    notifyListeners();

    try {
      _wallets = await DatabaseHelper.instance.getWallets();
      HomeWidgetHelper.syncWidget();
    } catch (e) {
      _wallets = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addWallet(String name, String type, {double initialBalance = 0.0, String currency = 'Rp'}) async {
    final newWallet = WalletModel(name: name, type: type, balance: initialBalance, currency: currency);
    await DatabaseHelper.instance.createWallet(newWallet);
    await fetchWallets();
  }

  Future<void> updateInitialBalance(WalletModel wallet, double newBalance) async {
    final updatedWallet = WalletModel(
      id: wallet.id,
      name: wallet.name,
      type: wallet.type,
      balance: newBalance,
      currentBalance: wallet.currentBalance,
      currency: wallet.currency,
    );
    await DatabaseHelper.instance.updateWallet(updatedWallet);
    await fetchWallets();
  }

  Future<void> updateWallet(WalletModel wallet) async {
    await DatabaseHelper.instance.updateWallet(wallet);
    await fetchWallets();
  }

  Future<void> deleteWallet(int id) async {
    await DatabaseHelper.instance.deleteWallet(id);
    await fetchWallets();
  }

  WalletModel? getWalletById(int? id) {
    if (id == null) return null;
    try {
      return _wallets.firstWhere((w) => w.id == id);
    } catch (e) {
      return null;
    }
  }
}
