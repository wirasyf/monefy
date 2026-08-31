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
    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);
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
                          const Text(
                            'TOTAL BALANCE',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(width: 8),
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
                  const SizedBox(height: 12),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _isBalanceHidden ? 'Rp •••••••' : currencyFormat.format(txProvider.balance),
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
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
                                    const Text(
                                      'INCOME',
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
                                    ),
                                    const SizedBox(height: 2),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        _isBalanceHidden ? 'Rp •••••' : currencyFormat.format(txProvider.totalIncome),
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
                                    const Text(
                                      'EXPENSE',
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1),
                                    ),
                                    const SizedBox(height: 2),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        _isBalanceHidden ? 'Rp •••••' : currencyFormat.format(txProvider.totalExpense),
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
                  hintText: 'Search transactions...',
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
                          isAll ? 'All Wallets' : wallet!.name,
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
                const Text(
                  'RECENT TRANSACTIONS',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: NeuTheme.neuDecoration(context, 
                    color: theme.purple,
                    offset: const Offset(2, 2),
                  ),
                  child: Text(
                    '${txProvider.transactions.length} items',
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
                        const Text(
                          'No transactions yet',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Tap + to add your first record',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey),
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
                                Text('DELETE', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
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
                                title: const Text('Delete this transaction?', style: TextStyle(fontWeight: FontWeight.w900)),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.bold))),
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text('Delete', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                            );
                          },
                          onDismissed: (direction) {
                            txProvider.deleteTransaction(tx.id!);
                            Provider.of<BackupProvider>(context, listen: false).backupDatabase();
                          },
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddTransactionScreen(existingTransaction: tx),
                                ),
                              );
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
                                        tx.category,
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
                                    '${isIncome ? '+' : '-'}${currencyFormat.format(tx.amount)}',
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
            );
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
