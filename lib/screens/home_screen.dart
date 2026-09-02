import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../providers/wallet_provider.dart';
import '../providers/backup_provider.dart';
import '../theme/neubrutalism_theme.dart';
import '../widgets/neu_card.dart';
import 'add_transaction_screen.dart';
import 'settings_screen.dart';
import '../utils/translations.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isBalanceHidden = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TransactionProvider>(context, listen: false).fetchTransactions();
      Provider.of<WalletProvider>(context, listen: false).fetchWallets();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = NeuTheme.of(context);
    final txProvider = Provider.of<TransactionProvider>(context);
    final walletProvider = Provider.of<WalletProvider>(context);
    
    // Determine the currency and all-time balance
    final selectedWallet = walletProvider.getWalletById(txProvider.selectedWalletId);
    final mainCurrency = selectedWallet?.currency ?? (walletProvider.wallets.isNotEmpty ? walletProvider.wallets.first.currency : 'Rp');
    final mainCurrencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: '$mainCurrency ', decimalDigits: 0);

    // Calculate real all-time balance from wallets
    final double allTimeBalance = selectedWallet != null
        ? selectedWallet.currentBalance
        : walletProvider.wallets.fold(0.0, (sum, w) => sum + w.currentBalance);

    final double monthlyNet = txProvider.monthlyCashflow;
    
    final dateFormat = DateFormat('dd MMM yyyy');

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            SizedBox(width: 8),
            Text('Monefy') 
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(
            color: theme.border,
            height: 3,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(2, 2)),
            child: IconButton(
              icon: Icon(Icons.settings, size: 22, color: theme.text),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SettingsScreen()),
                );
              },
              tooltip: 'Settings',
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Balance Card
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: NeuCard(
              color: theme.secondary,
              shadowOffset: NeuTheme.shadowOffsetLarge,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            'TOTAL BALANCE'.tr(context).toUpperCase(),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: theme.surface,
                              border: Border.all(color: theme.border, width: 1.5),
                            ),
                            child: Text(
                              'All Time'.tr(context),
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: theme.text,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _isBalanceHidden = !_isBalanceHidden;
                              });
                            },
                            child: Icon(
                              _isBalanceHidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              size: 18,
                              color: theme.text,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => txProvider.previousMonth(),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: NeuTheme.neuDecoration(context, 
                                color: theme.surface,
                                offset: const Offset(2, 2),
                              ),
                              child: Icon(Icons.chevron_left, size: 20, color: theme.text),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: NeuTheme.neuDecoration(context, 
                              color: theme.surface,
                              offset: const Offset(2, 2),
                            ),
                            child: Text(
                              DateFormat('MMM yyyy').format(txProvider.selectedMonth),
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => txProvider.nextMonth(),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: NeuTheme.neuDecoration(context, 
                                color: theme.surface,
                                offset: const Offset(2, 2),
                              ),
                              child: Icon(Icons.chevron_right, size: 20, color: theme.text),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _isBalanceHidden ? '$mainCurrency •••••••' : mainCurrencyFormat.format(allTimeBalance),
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        '${'Net this month'.tr(context)}: ',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: theme.text.withValues(alpha: 0.7),
                        ),
                      ),
                      Text(
                        _isBalanceHidden
                            ? '•••••'
                            : '${monthlyNet >= 0 ? '+' : ''}${mainCurrencyFormat.format(monthlyNet)}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: monthlyNet >= 0 ? Colors.green.shade800 : Colors.red.shade800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      // Income
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: NeuTheme.neuDecoration(context, 
                            color: theme.primary,
                            offset: const Offset(2, 2),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.arrow_downward_rounded, color: theme.text, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'INCOME'.tr(context).toUpperCase(),
                                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
                                    ),
                                    const SizedBox(height: 2),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        _isBalanceHidden ? '$mainCurrency •••••' : mainCurrencyFormat.format(txProvider.totalIncome),
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Expense
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: NeuTheme.neuDecoration(context, 
                            color: theme.accent,
                            offset: const Offset(2, 2),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.arrow_upward_rounded, color: theme.text, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'EXPENSE'.tr(context).toUpperCase(),
                                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
                                    ),
                                    const SizedBox(height: 2),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        _isBalanceHidden ? '$mainCurrency •••••' : mainCurrencyFormat.format(txProvider.totalExpense),
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Container(
              decoration: NeuTheme.neuDecoration(context, color: theme.surface),
              child: TextField(
                onChanged: (val) => txProvider.setSearchQuery(val),
                style: const TextStyle(fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                hintText: 'Search transactions...'.tr(context),
                  prefixIcon: Icon(Icons.search, color: theme.text),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Wallet Filter
          Consumer<WalletProvider>(
            builder: (context, walletProvider, child) {
              if (walletProvider.wallets.isEmpty) return const SizedBox.shrink();
              return SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: walletProvider.wallets.length + 1,
                  itemBuilder: (context, index) {
                    final isAll = index == 0;
                    final wallet = isAll ? null : walletProvider.wallets[index - 1];
                    final isSelected = txProvider.selectedWalletId == (isAll ? null : wallet!.id);

                    return GestureDetector(
                      onTap: () => txProvider.setWalletFilter(isAll ? null : wallet!.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: NeuTheme.neuDecoration(context,
                          color: isSelected ? theme.primary : theme.surface,
                          offset: isSelected ? const Offset(2, 2) : NeuTheme.shadowOffset,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          isAll ? 'All Wallets'.tr(context) : wallet!.name.tr(context),
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: isSelected ? Colors.white : theme.text,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 24),

          // Section Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'RECENT TRANSACTIONS'.tr(context),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: NeuTheme.neuDecoration(context, 
                    color: theme.purple,
                    offset: const Offset(2, 2),
                  ),
                  child: Text(
                    '${txProvider.transactions.length} ${'items'.tr(context)}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Transaction List
          Expanded(
            child: txProvider.transactions.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: NeuTheme.neuDecoration(context, color: theme.surface),
                          child: Icon(Icons.inbox_outlined, size: 48, color: theme.text),
                        ),
                        const SizedBox(height: 16),
                         Text(
                          'No transactions yet'.tr(context),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 4),
                         Text(
                          'Tap + to add your first record'.tr(context),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: txProvider.transactions.length,
                    itemBuilder: (context, index) {
                      final tx = txProvider.transactions[index];
                      final isIncome = tx.type == 'Income';
                      
                      final itemWallet = walletProvider.getWalletById(tx.walletId);
                      final itemCurrency = itemWallet?.currency ?? 'Rp';
                      final itemCurrencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: '$itemCurrency ', decimalDigits: 0);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: Dismissible(
                          key: Key(tx.id.toString()),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            decoration: NeuTheme.neuDecoration(context, color: theme.accent),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Icon(Icons.delete_outline, color: theme.text, size: 22),
                                SizedBox(width: 6),
                                Text('DELETE'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                              ],
                            ),
                          ),
                          confirmDismiss: (direction) async {
                            return await showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(color: theme.border, width: 3),
                                  borderRadius: BorderRadius.circular(0),
                                ),
                                title: Text('Delete this transaction?'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900)),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Cancel'.tr(context), style: const TextStyle(fontWeight: FontWeight.bold))),
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: Text('Delete'.tr(context), style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                            );
                          },
                          onDismissed: (direction) async {
                            await txProvider.deleteTransaction(tx.id!);
                            if (context.mounted) {
                              Provider.of<WalletProvider>(context, listen: false).fetchWallets();
                              Provider.of<BackupProvider>(context, listen: false).backupDatabase(silent: true);
                            }
                          },
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddTransactionScreen(existingTransaction: tx),
                                ),
                              ).then((_) {
                                if (context.mounted) {
                                  walletProvider.fetchWallets();
                                }
                              });
                            },
                            child: NeuCard(
                              color: theme.surface,
                              padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                // Type Icon
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: NeuTheme.neuDecoration(context, 
                                    color: isIncome ? theme.primary : theme.accent,
                                    offset: const Offset(2, 2),
                                  ),
                                  child: Center(
                                    child: Icon(
                                      isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                                      size: 24,
                                      color: theme.text,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                // Details
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tx.category.tr(context),
                                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${dateFormat.format(tx.date)}${tx.notes.isNotEmpty ? ' • ${tx.notes}' : ''}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: theme.text.withValues(alpha: 0.6),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                // Amount
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: NeuTheme.neuDecoration(context, 
                                    color: isIncome ? theme.primary : theme.accent,
                                    offset: const Offset(2, 2),
                                  ),
                                  child: Text(
                                    '${isIncome ? '+' : '-'}${itemCurrencyFormat.format(tx.amount)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                ],
                              ),
                          ),
                        ),
                        )
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: Container(
        decoration: NeuTheme.neuDecoration(context, 
          color: theme.secondary,
          offset: NeuTheme.shadowOffset,
        ),
        child: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddTransactionScreen()),
            ).then((_) {
              if (context.mounted) {
                walletProvider.fetchWallets();
              }
            });
          },
          backgroundColor: theme.secondary,
          elevation: 0,
          shape: const RoundedRectangleBorder(),
          child: Icon(Icons.add, size: 32, color: theme.text),
        ),
      ),
    );
  }
}
