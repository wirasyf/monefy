import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../providers/wallet_provider.dart';
import '../theme/neubrutalism_theme.dart';
import '../widgets/neu_card.dart';
import '../utils/translations.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = NeuTheme.of(context);
    final txProvider = Provider.of<TransactionProvider>(context);
    final walletProvider = Provider.of<WalletProvider>(context);

    final selectedWallet = walletProvider.getWalletById(txProvider.selectedWalletId);
    final mainCurrency = selectedWallet?.currency ?? (walletProvider.wallets.isNotEmpty ? walletProvider.wallets.first.currency : 'Rp');
    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: '$mainCurrency ', decimalDigits: 0);

    final totalIncome = txProvider.totalIncome;
    final totalExpense = txProvider.totalExpense;
    final netCashflow = totalIncome - totalExpense;

    // Filter only expenses for selected month
    final expenseTransactions = txProvider.transactions.where((t) => t.type == 'Expense').toList();

    // Group expenses by category
    final Map<String, double> categoryTotals = {};
    for (var tx in expenseTransactions) {
      categoryTotals[tx.category] = (categoryTotals[tx.category] ?? 0.0) + tx.amount;
    }

    // Sort categories descending by amount
    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Neubrutalism colors palette for categories
    final List<Color> categoryColors = [
      theme.accent,
      theme.secondary,
      theme.primary,
      theme.purple,
      theme.blue,
      theme.pink,
      Colors.tealAccent.shade400,
      Colors.orangeAccent,
    ];

    // Calculate days passed or total days in selected month for average calculation
    final now = DateTime.now();
    final isCurrentMonth = txProvider.selectedMonth.year == now.year && txProvider.selectedMonth.month == now.month;
    final int daysCount = isCurrentMonth ? now.day : DateTime(txProvider.selectedMonth.year, txProvider.selectedMonth.month + 1, 0).day;
    final double dailyAverage = daysCount > 0 ? (totalExpense / daysCount) : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text('Analytics'.tr(context)),
        automaticallyImplyLeading: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: theme.border, height: 3),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 84),
        children: [
          // Month Navigator Card
          NeuCard(
            color: theme.surface,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'CASHFLOW OVERVIEW'.tr(context).toUpperCase(),
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                ),
                Container(
                  decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(2, 2)),
                  padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () => txProvider.previousMonth(),
                        child: Padding(
                          padding: const EdgeInsets.all(2.0),
                          child: Icon(Icons.chevron_left, size: 18, color: theme.text),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: Text(
                          DateFormat('MMM yyyy').format(txProvider.selectedMonth),
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => txProvider.nextMonth(),
                        child: Padding(
                          padding: const EdgeInsets.all(2.0),
                          child: Icon(Icons.chevron_right, size: 18, color: theme.text),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Income vs Expense Summary Cards
          Row(
            children: [
              // Income Card
              Expanded(
                child: NeuCard(
                  color: theme.primary,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.arrow_downward_rounded, size: 18, color: theme.text),
                          const SizedBox(width: 4),
                          Text('INCOME'.tr(context).toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          currencyFormat.format(totalIncome),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Expense Card
              Expanded(
                child: NeuCard(
                  color: theme.accent,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.arrow_upward_rounded, size: 18, color: theme.text),
                          const SizedBox(width: 4),
                          Text('EXPENSE'.tr(context).toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          currencyFormat.format(totalExpense),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Net Cashflow Bar Card
          NeuCard(
            color: theme.surface,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${'Net this month'.tr(context)}:',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${netCashflow >= 0 ? '+' : ''}${currencyFormat.format(netCashflow)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                      color: netCashflow >= 0 ? Colors.green.shade800 : Colors.red.shade800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Financial Insights Card
          if (sortedCategories.isNotEmpty) ...[
            Text(
              'FINANCIAL INSIGHTS'.tr(context),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.5),
            ),
            const SizedBox(height: 10),
            NeuCard(
              color: theme.secondary,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb_outline, size: 20, color: theme.text),
                      const SizedBox(width: 8),
                      Text(
                        'Monthly Insights'.tr(context),
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${'Largest expense this month is'.tr(context)} "${sortedCategories.first.key.tr(context)}" ${'with'.tr(context)} ${currencyFormat.format(sortedCategories.first.value)} (${totalExpense > 0 ? ((sortedCategories.first.value / totalExpense) * 100).toStringAsFixed(1) : 0}% ${'of total expenses'.tr(context)}).',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: theme.text),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${'Daily spending average'.tr(context)}: ~${currencyFormat.format(dailyAverage)} / ${'day'.tr(context)}.',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: theme.text),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Category Breakdown Section
          Text(
            'EXPENSE BY CATEGORY'.tr(context),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.5),
          ),
          const SizedBox(height: 10),

          if (sortedCategories.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 30.0),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: NeuTheme.neuDecoration(context, color: theme.surface),
                      child: Icon(Icons.pie_chart_outline, size: 44, color: theme.text),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No expenses this month'.tr(context),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            // Colorful Segmented Distribution Bar
            Container(
              height: 22,
              decoration: BoxDecoration(
                color: theme.surface,
                border: Border.all(color: theme.border, width: 2.5),
              ),
              child: Row(
                children: sortedCategories.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final item = entry.value;
                  final flex = (totalExpense > 0 ? (item.value / totalExpense * 1000).toInt() : 0).clamp(1, 1000);
                  final color = categoryColors[idx % categoryColors.length];

                  return Expanded(
                    flex: flex,
                    child: Container(
                      color: color,
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),

            // Category Breakdown List
            ...sortedCategories.asMap().entries.map((entry) {
              final idx = entry.key;
              final cat = entry.value.key;
              final amount = entry.value.value;
              final percent = totalExpense > 0 ? (amount / totalExpense) : 0.0;
              final color = categoryColors[idx % categoryColors.length];

              return Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: NeuCard(
                  color: theme.surface,
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: color,
                                  border: Border.all(color: theme.border, width: 1.5),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                cat.tr(context),
                                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                              ),
                            ],
                          ),
                          Text(
                            '${currencyFormat.format(amount)} (${(percent * 100).toStringAsFixed(1)}%)',
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Progress Bar
                      Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: theme.background,
                          border: Border.all(color: theme.border, width: 1.5),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: percent.clamp(0.0, 1.0),
                          child: Container(color: color),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
