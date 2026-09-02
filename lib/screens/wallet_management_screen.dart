import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/wallet_provider.dart';
import '../models/wallet.dart';
import '../theme/neubrutalism_theme.dart';
import '../widgets/neu_card.dart';
import 'package:intl/intl.dart';
import '../utils/translations.dart';

class WalletManagementScreen extends StatefulWidget {
  const WalletManagementScreen({super.key});

  @override
  State<WalletManagementScreen> createState() => _WalletManagementScreenState();
}

class _WalletManagementScreenState extends State<WalletManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<WalletProvider>(context, listen: false).fetchWallets();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = NeuTheme.of(context);
    final provider = Provider.of<WalletProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Wallets'.tr(context)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: theme.border, height: 3),
        ),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.wallets.isEmpty
              ? Center(
                  child: Text('No wallets found.'.tr(context), style: const TextStyle(fontWeight: FontWeight.bold)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.wallets.length,
                  itemBuilder: (context, index) {
                    final wallet = provider.wallets[index];
                    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: '${wallet.currency} ', decimalDigits: 0);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GestureDetector(
                        onTap: () => _showEditBalanceDialog(context, wallet, theme),
                        child: NeuCard(
                          color: theme.surface,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: NeuTheme.neuDecoration(context, color: theme.primary, offset: const Offset(2, 2)),
                                child: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      wallet.name.tr(context),
                                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                                    ),
                                    Text(
                                      wallet.type.tr(context),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: theme.text.withValues(alpha: 0.6),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    currencyFormat.format(wallet.currentBalance),
                                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                                  ),
                                  if (wallet.id != 1)
                                    IconButton(
                                      icon: Icon(Icons.delete_outline, color: theme.accent, size: 20),
                                      onPressed: () => _showDeleteDialog(context, wallet.id!, wallet.name, theme),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: Container(
        decoration: NeuTheme.neuDecoration(context,
          color: theme.secondary,
          offset: NeuTheme.shadowOffset,
        ),
        child: FloatingActionButton(
          onPressed: () => _showAddDialog(context, theme),
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Icon(Icons.add, color: theme.text, size: 28),
        ),
      ),
    );
  }

  void _showAddDialog(BuildContext context, NeuThemeExtension theme) {
    final nameController = TextEditingController();
    final balanceController = TextEditingController();
    final currencyController = TextEditingController(text: 'Rp');
    String selectedType = 'Cash';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(
            side: BorderSide(color: theme.border, width: 3),
            borderRadius: BorderRadius.circular(0),
          ),
          title: Text('Add Wallet'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: NeuTheme.neuDecoration(context, color: theme.surface),
                child: TextField(
                  controller: nameController,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Name'.tr(context),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: NeuTheme.neuDecoration(context, color: theme.surface),
                child: TextField(
                  controller: currencyController,
                  decoration: InputDecoration(
                    hintText: 'Currency Symbol'.tr(context),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: NeuTheme.neuDecoration(context, color: theme.surface),
                child: TextField(
                  controller: balanceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'Initial Balance'.tr(context),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: NeuTheme.neuDecoration(context, color: theme.surface),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedType,
                    isExpanded: true,
                    style: TextStyle(fontWeight: FontWeight.bold, color: theme.text, fontFamily: 'Outfit'),
                    items: ['Cash', 'Bank', 'Digital'].map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value.tr(context)),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => selectedType = val);
                    },
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel'.tr(context), style: TextStyle(fontWeight: FontWeight.bold, color: theme.text)),
            ),
            TextButton(
              onPressed: () {
                if (nameController.text.trim().isNotEmpty) {
                  final initialBalance = double.tryParse(balanceController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0.0;
                  final currency = currencyController.text.trim().isNotEmpty ? currencyController.text.trim() : 'Rp';
                  Provider.of<WalletProvider>(context, listen: false)
                      .addWallet(nameController.text.trim(), selectedType, initialBalance: initialBalance, currency: currency);
                  Navigator.pop(ctx);
                }
              },
              child: Text('Add'.tr(context), style: TextStyle(fontWeight: FontWeight.bold, color: theme.text)),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditBalanceDialog(BuildContext context, WalletModel wallet, NeuThemeExtension theme) {
    final balanceController = TextEditingController(
      text: wallet.balance > 0 ? wallet.balance.toInt().toString() : '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          side: BorderSide(color: theme.border, width: 3),
          borderRadius: BorderRadius.circular(0),
        ),
        title: Text('Edit Wallet'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: NeuTheme.neuDecoration(context, color: theme.surface),
              child: TextField(
                controller: balanceController,
                autofocus: true,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Initial Balance'.tr(context),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  prefixText: '${wallet.currency} ',
                ),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel'.tr(context), style: TextStyle(fontWeight: FontWeight.bold, color: theme.text)),
          ),
          TextButton(
            onPressed: () {
              final newBalance = double.tryParse(balanceController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0.0;
              Provider.of<WalletProvider>(context, listen: false).updateInitialBalance(wallet, newBalance);
              Navigator.pop(ctx);
            },
            child: Text('Save'.tr(context), style: TextStyle(fontWeight: FontWeight.bold, color: theme.primary)),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, int walletId, String walletName, NeuThemeExtension theme) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          side: BorderSide(color: theme.border, width: 3),
          borderRadius: BorderRadius.circular(0),
        ),
        title: Text('Delete Wallet?'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900)),
        content: Text('Are you sure you want to delete "%s"? Transactions linked to this wallet will be moved to the default "Tunai" wallet.'.tr(context).replaceAll('%s', walletName), style: const TextStyle(fontWeight: FontWeight.w500)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel'.tr(context), style: TextStyle(fontWeight: FontWeight.bold, color: theme.text)),
          ),
          TextButton(
            onPressed: () {
              Provider.of<WalletProvider>(context, listen: false).deleteWallet(walletId);
              Navigator.pop(ctx);
            },
            child: Text('Delete'.tr(context), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
