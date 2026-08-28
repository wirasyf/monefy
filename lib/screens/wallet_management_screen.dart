import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/wallet_provider.dart';
import '../theme/neubrutalism_theme.dart';
import '../widgets/neu_card.dart';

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
        title: const Text('Manage Wallets'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: theme.border, height: 3),
        ),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.wallets.isEmpty
              ? const Center(
                  child: Text('No wallets found.', style: TextStyle(fontWeight: FontWeight.bold)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.wallets.length,
                  itemBuilder: (context, index) {
                    final wallet = provider.wallets[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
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
                                    wallet.name,
                                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                                  ),
                                  Text(
                                    wallet.type,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: theme.text.withValues(alpha: 0.6),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (wallet.id != 1) // Don't allow deleting default Tunai wallet
                              IconButton(
                                icon: Icon(Icons.delete_outline, color: theme.accent),
                                onPressed: () {
                                  _showDeleteDialog(context, wallet.id!, wallet.name, theme);
                                },
                              ),
                          ],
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
    String selectedType = 'Cash';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(
            side: BorderSide(color: theme.border, width: 3),
            borderRadius: BorderRadius.circular(0),
          ),
          title: const Text('Add Wallet', style: TextStyle(fontWeight: FontWeight.w900)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: NeuTheme.neuDecoration(context, color: theme.surface),
                child: TextField(
                  controller: nameController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'Wallet Name',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                        child: Text(value),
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
              child: Text('Cancel', style: TextStyle(fontWeight: FontWeight.bold, color: theme.text)),
            ),
            TextButton(
              onPressed: () {
                if (nameController.text.trim().isNotEmpty) {
                  Provider.of<WalletProvider>(context, listen: false)
                      .addWallet(nameController.text.trim(), selectedType);
                  Navigator.pop(ctx);
                }
              },
              child: Text('Add', style: TextStyle(fontWeight: FontWeight.bold, color: theme.text)),
            ),
          ],
        ),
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
        title: const Text('Delete Wallet?', style: TextStyle(fontWeight: FontWeight.w900)),
        content: Text('Are you sure you want to delete "$walletName"? Transactions linked to this wallet will be moved to the default "Tunai" wallet.', style: const TextStyle(fontWeight: FontWeight.w500)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(fontWeight: FontWeight.bold, color: theme.text)),
          ),
          TextButton(
            onPressed: () {
              Provider.of<WalletProvider>(context, listen: false).deleteWallet(walletId);
              Navigator.pop(ctx);
            },
            child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
