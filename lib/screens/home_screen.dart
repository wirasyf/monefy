import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../providers/wallet_provider.dart';
import '../providers/backup_provider.dart';
import '../providers/recurring_provider.dart';
import '../theme/neubrutalism_theme.dart';
import '../widgets/neu_card.dart';
import 'add_transaction_screen.dart';
import 'debt_screen.dart';
import 'recurring_screen.dart';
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
      Provider.of<RecurringProvider>(context, listen: false).fetchRecurring();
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
        automaticallyImplyLeading: false,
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
      ),
      body: Column(
        children: [
          // Balance Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: NeuCard(
              color: theme.secondary,
              shadowOffset: NeuTheme.shadowOffsetLarge,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                'CURRENT BALANCE'.tr(context).toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.0,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: theme.surface,
                                border: Border.all(color: theme.border, width: 1.2),
                              ),
                              child: Text(
                                'All Wallets'.tr(context),
                                style: TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w800,
                                  color: theme.text,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _isBalanceHidden = !_isBalanceHidden;
                                });
                              },
                              child: Icon(
                                _isBalanceHidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                size: 17,
                                color: theme.text,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Monthly Cashflow label + Month Navigator
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'MONTHLY CASHFLOW'.tr(context).toUpperCase(),
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                              color: theme.text.withValues(alpha: 0.55),
                            ),
                          ),
                          const SizedBox(height: 2),
                      Container(
                        decoration: NeuTheme.neuDecoration(
                          context, 
                          color: theme.surface,
                          offset: const Offset(2, 2),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              onTap: () => txProvider.previousMonth(),
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                color: Colors.transparent,
                                child: Icon(Icons.chevron_left, size: 18, color: theme.text),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: Text(
                                DateFormat('MMM yyyy').format(txProvider.selectedMonth),
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => txProvider.nextMonth(),
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                color: Colors.transparent,
                                child: Icon(Icons.chevron_right, size: 18, color: theme.text),
                              ),
                            ),
                          ],
                        ),
                      ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _isBalanceHidden ? '$mainCurrency •••••••' : mainCurrencyFormat.format(allTimeBalance),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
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
                      Flexible(
                        child: Text(
                          _isBalanceHidden
                              ? '•••••'
                              : '${monthlyNet >= 0 ? '+' : ''}${mainCurrencyFormat.format(monthlyNet)}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: monthlyNet >= 0 ? Colors.green.shade800 : Colors.red.shade800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      // Income
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          decoration: NeuTheme.neuDecoration(context, 
                            color: theme.primary,
                            offset: const Offset(2, 2),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.arrow_downward_rounded, color: theme.text, size: 18),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'INCOME'.tr(context).toUpperCase(),
                                      style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        _isBalanceHidden ? '$mainCurrency •••••' : mainCurrencyFormat.format(txProvider.totalIncome),
                                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Expense
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          decoration: NeuTheme.neuDecoration(context, 
                            color: theme.accent,
                            offset: const Offset(2, 2),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.arrow_upward_rounded, color: theme.text, size: 18),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'EXPENSE'.tr(context).toUpperCase(),
                                      style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        _isBalanceHidden ? '$mainCurrency •••••' : mainCurrencyFormat.format(txProvider.totalExpense),
                                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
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
          const SizedBox(height: 12),

          // Due Bills & Subscriptions Alert Banner
          Consumer<RecurringProvider>(
            builder: (context, recurringProvider, _) {
              final dueList = recurringProvider.dueRecurringList;
              if (dueList.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 12.0),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: NeuTheme.neuDecoration(context, color: theme.accent, offset: const Offset(2, 2)),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, size: 26, color: theme.text),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${dueList.length} ${'bills due today!'.tr(context)}',
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                            ),
                            Text(
                              dueList.map((e) => e.title).join(', '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11, color: theme.text.withValues(alpha: 0.8)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const RecurringScreen()),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(1, 1)),
                          child: Text(
                            'Review'.tr(context),
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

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
                height: 42,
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
          const SizedBox(height: 14),

          // Quick Shortcuts (Debts & Subscriptions)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const DebtScreen()),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                      decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(2, 2)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.handshake_outlined, size: 16, color: theme.text),
                          const SizedBox(width: 6),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Debts & Loans'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const RecurringScreen()),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                      decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(2, 2)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.repeat, size: 16, color: theme.text),
                          const SizedBox(width: 6),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Subscriptions'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Section Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'RECENT TRANSACTIONS'.tr(context),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                  decoration: NeuTheme.neuDecoration(context, 
                    color: theme.purple,
                    offset: const Offset(2, 2),
                  ),
                  child: Text(
                    '${txProvider.transactions.length} ${'items'.tr(context)}',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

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
                    padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 84.0),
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
                                const SizedBox(width: 6),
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
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            child: Row(
                              children: [
                                // Type Icon
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: NeuTheme.neuDecoration(context, 
                                    color: isIncome ? theme.primary : theme.accent,
                                    offset: const Offset(2, 2),
                                  ),
                                  child: Center(
                                    child: Icon(
                                      isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                                      size: 22,
                                      color: theme.text,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Details
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tx.category.tr(context),
                                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${dateFormat.format(tx.date)}${tx.notes.isNotEmpty ? ' • ${tx.notes}' : ''}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: theme.text.withValues(alpha: 0.6),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Amount
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                  decoration: NeuTheme.neuDecoration(context, 
                                    color: isIncome ? theme.primary : theme.accent,
                                    offset: const Offset(2, 2),
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '${isIncome ? '+' : '-'}${itemCurrencyFormat.format(tx.amount)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 12,
                                      ),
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
