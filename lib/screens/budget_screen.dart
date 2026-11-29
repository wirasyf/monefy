import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/budget_provider.dart';
import '../providers/goal_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/wallet_provider.dart';
import '../models/budget.dart';
import '../models/goal.dart';
import '../models/transaction.dart';
import '../theme/neubrutalism_theme.dart';
import '../widgets/neu_card.dart';
import '../utils/translations.dart';
import '../utils/haptic_helper.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  int _selectedTab = 0; // 0: Budgets, 1: Savings Goals

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<BudgetProvider>(context, listen: false).fetchBudgets();
      Provider.of<GoalProvider>(context, listen: false).fetchGoals();
    });
  }

  // --- BUDGET DIALOGS ---

  void _showAddOrEditBudgetDialog({BudgetModel? existingBudget}) async {
    final theme = NeuTheme.of(context);
    final txProvider = Provider.of<TransactionProvider>(context, listen: false);
    final budgetProvider = Provider.of<BudgetProvider>(context, listen: false);

    final expenseCategories = await txProvider.getCategories('Expense');
    if (!mounted) return;

    if (expenseCategories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please create expense categories first'.tr(context))),
      );
      return;
    }

    String selectedCategory = existingBudget?.category ?? expenseCategories.first;
    final amountController = TextEditingController(
      text: existingBudget != null ? existingBudget.amount.toInt().toString() : '',
    );

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                side: BorderSide(color: theme.border, width: 3),
                borderRadius: BorderRadius.circular(0),
              ),
              backgroundColor: theme.surface,
              title: Text(
                existingBudget != null ? 'Edit Budget'.tr(context) : 'Set Category Budget'.tr(context),
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CATEGORY'.tr(context),
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(2, 2)),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedCategory,
                        isExpanded: true,
                        items: expenseCategories.map((cat) {
                          return DropdownMenuItem(
                            value: cat,
                            child: Text(cat.tr(context), style: const TextStyle(fontWeight: FontWeight.bold)),
                          );
                        }).toList(),
                        onChanged: existingBudget != null
                            ? null
                            : (val) {
                                if (val != null) {
                                  setDialogState(() {
                                    selectedCategory = val;
                                  });
                                }
                              },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'MONTHLY LIMIT'.tr(context),
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(2, 2)),
                    child: TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      decoration: const InputDecoration(
                        hintText: 'e.g. 2000000',
                        border: InputBorder.none,
                        prefixText: 'Rp ',
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
                GestureDetector(
                  onTap: () async {
                    final raw = amountController.text.replaceAll('.', '').replaceAll(',', '').trim();
                    final parsed = double.tryParse(raw);
                    if (parsed == null || parsed <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Please enter a valid amount'.tr(context))),
                      );
                      return;
                    }
                    await budgetProvider.setBudget(selectedCategory, parsed);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: NeuTheme.neuDecoration(context, color: theme.primary, offset: const Offset(2, 2)),
                    child: Text('Save'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900)),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDeleteBudget(BudgetModel budget) async {
    final theme = NeuTheme.of(context);
    final budgetProvider = Provider.of<BudgetProvider>(context, listen: false);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          side: BorderSide(color: theme.border, width: 3),
          borderRadius: BorderRadius.circular(0),
        ),
        title: Text('Delete Budget?'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900)),
        content: Text('${'Delete budget limit for'.tr(context)} "${budget.category.tr(context)}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel'.tr(context), style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete'.tr(context), style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true && budget.id != null) {
      await budgetProvider.deleteBudget(budget.id!);
    }
  }

  // --- GOAL DIALOGS ---

  void _showAddOrEditGoalDialog({GoalModel? existingGoal}) async {
    final theme = NeuTheme.of(context);
    final goalProvider = Provider.of<GoalProvider>(context, listen: false);

    final titleController = TextEditingController(text: existingGoal?.title ?? '');
    final targetController = TextEditingController(
      text: existingGoal != null ? existingGoal.targetAmount.toInt().toString() : '',
    );
    final notesController = TextEditingController(text: existingGoal?.notes ?? '');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          side: BorderSide(color: theme.border, width: 3),
          borderRadius: BorderRadius.circular(0),
        ),
        backgroundColor: theme.surface,
        title: Text(
          existingGoal != null ? 'Edit Savings Goal'.tr(context) : 'Add Savings Goal'.tr(context),
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('GOAL TITLE'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
            const SizedBox(height: 6),
            Container(
              decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(2, 2)),
              child: TextField(
                controller: titleController,
                style: const TextStyle(fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  hintText: 'e.g. Beli Laptop, Liburan'.tr(context),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text('TARGET AMOUNT'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
            const SizedBox(height: 6),
            Container(
              decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(2, 2)),
              child: TextField(
                controller: targetController,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontWeight: FontWeight.bold),
                decoration: const InputDecoration(
                  hintText: 'e.g. 15000000',
                  prefixText: 'Rp ',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text('NOTES (optional)'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
            const SizedBox(height: 6),
            Container(
              decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(2, 2)),
              child: TextField(
                controller: notesController,
                style: const TextStyle(fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  hintText: 'e.g. Target beli akhir tahun'.tr(context),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
          GestureDetector(
            onTap: () async {
              final title = titleController.text.trim();
              final parsedTarget = double.tryParse(targetController.text.replaceAll('.', '').trim());
              if (title.isEmpty || parsedTarget == null || parsedTarget <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Please enter valid title and target'.tr(context))),
                );
                return;
              }

              if (existingGoal != null) {
                final updated = existingGoal.copyWith(
                  title: title,
                  targetAmount: parsedTarget,
                  notes: notesController.text.trim(),
                );
                await goalProvider.updateGoal(updated);
              } else {
                final newGoal = GoalModel(
                  title: title,
                  targetAmount: parsedTarget,
                  notes: notesController.text.trim(),
                );
                await goalProvider.addGoal(newGoal);
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: NeuTheme.neuDecoration(context, color: theme.primary, offset: const Offset(2, 2)),
              child: Text('Save'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900)),
            ),
          ),
        ],
      ),
    );
  }

  void _showDepositOrWithdrawDialog(GoalModel goal, {bool isDeposit = true}) async {
    final theme = NeuTheme.of(context);
    final goalProvider = Provider.of<GoalProvider>(context, listen: false);
    final txProvider = Provider.of<TransactionProvider>(context, listen: false);
    final walletProvider = Provider.of<WalletProvider>(context, listen: false);
    final controller = TextEditingController();

    bool syncWithWallet = true;
    int? selectedWalletId = walletProvider.wallets.isNotEmpty ? walletProvider.wallets.first.id : null;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              side: BorderSide(color: theme.border, width: 3),
              borderRadius: BorderRadius.circular(0),
            ),
            backgroundColor: theme.surface,
            title: Text(
              isDeposit ? 'Deposit to Goal'.tr(context) : 'Withdraw from Goal'.tr(context),
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${goal.title} (${'Current'.tr(context)}: Rp ${NumberFormat.currency(locale: 'id_ID', symbol: '', decimalDigits: 0).format(goal.currentAmount).trim()})',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(2, 2)),
                    child: TextField(
                      controller: controller,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        hintText: isDeposit ? 'Deposit amount'.tr(context) : 'Withdraw amount'.tr(context),
                        prefixText: 'Rp ',
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Wallet sync toggle
                  if (walletProvider.wallets.isNotEmpty) ...[
                    GestureDetector(
                      onTap: () {
                        setDialogState(() {
                          syncWithWallet = !syncWithWallet;
                        });
                      },
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: syncWithWallet ? theme.primary : theme.surface,
                              border: Border.all(color: theme.border, width: 2),
                            ),
                            child: syncWithWallet
                                ? Icon(Icons.check, size: 14, color: theme.text)
                                : null,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              isDeposit
                                  ? 'Deduct from wallet balance'.tr(context)
                                  : 'Add to wallet balance'.tr(context),
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (syncWithWallet) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(2, 2)),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: selectedWalletId,
                            isExpanded: true,
                            items: walletProvider.wallets.map((w) {
                              return DropdownMenuItem<int>(
                                value: w.id,
                                child: Text(
                                  '${w.name} (${w.currency} ${NumberFormat.currency(locale: 'id_ID', symbol: '', decimalDigits: 0).format(w.currentBalance).trim()})',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setDialogState(() => selectedWalletId = val);
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('Cancel'.tr(context), style: TextStyle(fontWeight: FontWeight.bold, color: theme.text)),
              ),
              GestureDetector(
                onTap: () async {
                  final parsed = double.tryParse(controller.text.replaceAll('.', '').trim());
                  if (parsed != null && parsed > 0 && goal.id != null) {
                    if (!isDeposit && parsed > goal.currentAmount) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Cannot withdraw more than saved amount'.tr(context))),
                      );
                      return;
                    }

                    if (isDeposit) {
                      await goalProvider.depositToGoal(goal.id!, parsed);
                      if (syncWithWallet && selectedWalletId != null) {
                        final tx = TransactionModel(
                          date: DateTime.now(),
                          type: 'Expense',
                          category: 'Investment',
                          amount: parsed,
                          notes: '[Goal Deposit] ${goal.title}',
                          walletId: selectedWalletId,
                        );
                        await txProvider.addTransaction(tx);
                        await walletProvider.fetchWallets();
                      }
                    } else {
                      await goalProvider.withdrawFromGoal(goal.id!, parsed);
                      if (syncWithWallet && selectedWalletId != null) {
                        final tx = TransactionModel(
                          date: DateTime.now(),
                          type: 'Income',
                          category: 'Other',
                          amount: parsed,
                          notes: '[Goal Withdrawal] ${goal.title}',
                          walletId: selectedWalletId,
                        );
                        await txProvider.addTransaction(tx);
                        await walletProvider.fetchWallets();
                      }
                    }
                    AppHaptics.success();
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: NeuTheme.neuDecoration(context, color: isDeposit ? theme.primary : theme.accent, offset: const Offset(2, 2)),
                  child: Text(isDeposit ? 'Deposit'.tr(context) : 'Withdraw'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmDeleteGoal(GoalModel goal) async {
    final theme = NeuTheme.of(context);
    final goalProvider = Provider.of<GoalProvider>(context, listen: false);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          side: BorderSide(color: theme.border, width: 3),
          borderRadius: BorderRadius.circular(0),
        ),
        title: Text('Delete Goal?'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900)),
        content: Text('${'Delete savings goal'.tr(context)} "${goal.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel'.tr(context), style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete'.tr(context), style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true && goal.id != null) {
      await goalProvider.deleteGoal(goal.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = NeuTheme.of(context);
    final txProvider = Provider.of<TransactionProvider>(context);
    final budgetProvider = Provider.of<BudgetProvider>(context);
    final goalProvider = Provider.of<GoalProvider>(context);
    final walletProvider = Provider.of<WalletProvider>(context);

    final selectedWallet = walletProvider.getWalletById(txProvider.selectedWalletId);
    final mainCurrency = selectedWallet?.currency ?? (walletProvider.wallets.isNotEmpty ? walletProvider.wallets.first.currency : 'Rp');
    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: '$mainCurrency ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedTab == 0 ? 'Budgets'.tr(context) : 'Savings Goals'.tr(context)),
        automaticallyImplyLeading: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: theme.border, height: 3),
        ),
      ),
      body: Column(
        children: [
          // Top Segmented Switcher (Budgets vs Savings Goals)
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTab = 0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: NeuTheme.neuDecoration(
                        context,
                        color: _selectedTab == 0 ? theme.primary : theme.surface,
                        offset: _selectedTab == 0 ? const Offset(2, 2) : NeuTheme.shadowOffset,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.pie_chart_outline, size: 16, color: theme.text),
                          const SizedBox(width: 6),
                          Text('Budgets'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedTab = 1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: NeuTheme.neuDecoration(
                        context,
                        color: _selectedTab == 1 ? theme.secondary : theme.surface,
                        offset: _selectedTab == 1 ? const Offset(2, 2) : NeuTheme.shadowOffset,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.track_changes, size: 16, color: theme.text),
                          const SizedBox(width: 6),
                          Text('Savings Goals'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Body Views
          Expanded(
            child: _selectedTab == 0
                ? _buildBudgetsView(theme, txProvider, budgetProvider, currencyFormat)
                : _buildGoalsView(theme, goalProvider, currencyFormat),
          ),
        ],
      ),
    );
  }

  // --- VIEW 1: BUDGETS ---
  Widget _buildBudgetsView(
    NeuThemeExtension theme,
    TransactionProvider txProvider,
    BudgetProvider budgetProvider,
    NumberFormat currencyFormat,
  ) {
    final totalBudget = budgetProvider.getTotalBudget();
    final totalSpent = budgetProvider.getTotalSpent(txProvider.transactions);
    final totalRemaining = totalBudget - totalSpent;
    final overallRatio = totalBudget > 0 ? (totalSpent / totalBudget) : 0.0;
    final overallSafePerDay = budgetProvider.getSafeToSpendPerDay(totalRemaining, txProvider.selectedMonth);

    Color overallProgressColor = theme.primary;
    if (overallRatio > 0.90) {
      overallProgressColor = theme.accent;
    } else if (overallRatio > 0.70) {
      overallProgressColor = theme.secondary;
    }

    return ListView(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 84),
      children: [
        // Total Monthly Budget Summary Card
        NeuCard(
          color: theme.surface,
          shadowOffset: NeuTheme.shadowOffsetLarge,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'MONTHLY BUDGET'.tr(context).toUpperCase(),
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
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  currencyFormat.format(totalBudget),
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -1),
                ),
              ),
              const SizedBox(height: 10),
              // Progress Bar
              Container(
                height: 16,
                decoration: BoxDecoration(
                  color: theme.background,
                  border: Border.all(color: theme.border, width: 2.5),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: overallRatio.clamp(0.0, 1.0),
                  child: Container(color: overallProgressColor),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Spent'.tr(context), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: theme.text.withValues(alpha: 0.6))),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(currencyFormat.format(totalSpent), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text('Remaining'.tr(context), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: theme.text.withValues(alpha: 0.6))),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            totalRemaining >= 0 ? currencyFormat.format(totalRemaining) : '-${currencyFormat.format(totalRemaining.abs())}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: totalRemaining >= 0 ? Colors.green.shade800 : Colors.red.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('Daily Safe'.tr(context), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: theme.text.withValues(alpha: 0.6))),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(currencyFormat.format(overallSafePerDay), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Section Title & Add Button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'CATEGORY BUDGETS'.tr(context),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1.2),
            ),
            GestureDetector(
              onTap: () => _showAddOrEditBudgetDialog(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: NeuTheme.neuDecoration(context, color: theme.primary, offset: const Offset(2, 2)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 16, color: theme.text),
                    const SizedBox(width: 4),
                    Text('Set Budget'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (budgetProvider.budgets.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40.0),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: NeuTheme.neuDecoration(context, color: theme.surface),
                    child: Icon(Icons.savings_outlined, size: 48, color: theme.text),
                  ),
                  const SizedBox(height: 14),
                  Text('No budgets set yet'.tr(context), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text('Tap + to set your first budget limit'.tr(context), style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                ],
              ),
            ),
          )
        else
          ...budgetProvider.budgets.map((b) {
            final spent = budgetProvider.getSpentForCategory(b.category, txProvider.transactions);
            final remaining = b.amount - spent;
            final ratio = b.amount > 0 ? (spent / b.amount) : 0.0;
            final percent = (ratio * 100).toInt();
            final isOverbudget = spent > b.amount;
            final safePerDay = budgetProvider.getSafeToSpendPerDay(remaining, txProvider.selectedMonth);

            Color barColor = theme.primary;
            if (ratio > 0.90 || isOverbudget) {
              barColor = theme.accent;
            } else if (ratio > 0.70) {
              barColor = theme.secondary;
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: NeuCard(
                color: theme.surface,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: NeuTheme.neuDecoration(context, color: barColor, offset: const Offset(2, 2)),
                              child: Center(child: Icon(Icons.category_outlined, size: 18, color: theme.text)),
                            ),
                            const SizedBox(width: 10),
                            Text(b.category.tr(context), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                          ],
                        ),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => _showAddOrEditBudgetDialog(existingBudget: b),
                              child: Padding(padding: const EdgeInsets.all(4.0), child: Icon(Icons.edit_outlined, size: 18, color: theme.text)),
                            ),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: () => _confirmDeleteBudget(b),
                              child: Padding(padding: const EdgeInsets.all(4.0), child: Icon(Icons.delete_outline, size: 18, color: Colors.red.shade700)),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 12,
                      decoration: BoxDecoration(color: theme.background, border: Border.all(color: theme.border, width: 2)),
                      child: FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: ratio.clamp(0.0, 1.0), child: Container(color: barColor)),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${currencyFormat.format(spent)} / ${currencyFormat.format(b.amount)} ($percent%)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: theme.text.withValues(alpha: 0.8))),
                        Text(
                          isOverbudget ? '${'Overbudget by'.tr(context)} ${currencyFormat.format(spent - b.amount)}' : '${'Remaining'.tr(context)}: ${currencyFormat.format(remaining)}',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: isOverbudget ? Colors.red.shade800 : Colors.green.shade800),
                        ),
                      ],
                    ),
                    if (!isOverbudget && remaining > 0) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: theme.primary.withValues(alpha: 0.2), border: Border.all(color: theme.border, width: 1)),
                        child: Text('${'Safe to spend'.tr(context)}: ~${currencyFormat.format(safePerDay)} / ${'day'.tr(context)}', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: theme.text)),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  // --- VIEW 2: SAVINGS GOALS ---
  Widget _buildGoalsView(
    NeuThemeExtension theme,
    GoalProvider goalProvider,
    NumberFormat currencyFormat,
  ) {
    final totalTarget = goalProvider.totalTargetAmount;
    final totalSaved = goalProvider.totalSavedAmount;
    final overallRatio = totalTarget > 0 ? (totalSaved / totalTarget) : 0.0;
    final percent = (overallRatio * 100).toInt();

    return ListView(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 84),
      children: [
        // Overall Goals Summary Card
        NeuCard(
          color: theme.secondary,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('TOTAL SAVED GOALS'.tr(context).toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2),),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  currencyFormat.format(totalSaved),
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -1),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                height: 14,
                decoration: BoxDecoration(
                  color: theme.surface,
                  border: Border.all(color: theme.border, width: 2),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: overallRatio.clamp(0.0, 1.0),
                  child: Container(color: theme.primary),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${'Target'.tr(context)}: ${currencyFormat.format(totalTarget)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                  Text('$percent% ${'Achieved'.tr(context)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Section Title & Add Goal Button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('MY SAVINGS TARGETS'.tr(context), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
            GestureDetector(
              onTap: () => _showAddOrEditGoalDialog(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: NeuTheme.neuDecoration(context, color: theme.primary, offset: const Offset(2, 2)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 16, color: theme.text),
                    const SizedBox(width: 4),
                    Text('New Goal'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (goalProvider.goals.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40.0),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: NeuTheme.neuDecoration(context, color: theme.surface),
                    child: Icon(Icons.track_changes, size: 48, color: theme.text),
                  ),
                  const SizedBox(height: 14),
                  Text('No savings goals yet'.tr(context), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text('Tap + to create your first goal (e.g. New Laptop)'.tr(context), style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                ],
              ),
            ),
          )
        else
          ...goalProvider.goals.map((g) {
            final ratio = g.targetAmount > 0 ? (g.currentAmount / g.targetAmount) : 0.0;
            final gPercent = (ratio * 100).toInt();
            final remainingNeeded = (g.targetAmount - g.currentAmount).clamp(0.0, double.infinity);
            final isCompleted = g.currentAmount >= g.targetAmount;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: NeuCard(
                color: theme.surface,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: NeuTheme.neuDecoration(context, color: isCompleted ? theme.primary : theme.purple, offset: const Offset(2, 2)),
                              child: Center(child: Icon(isCompleted ? Icons.check_circle : Icons.savings_outlined, size: 18, color: theme.text)),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(g.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                                if (g.notes.isNotEmpty)
                                  Text(g.notes, style: TextStyle(fontSize: 11, color: theme.text.withValues(alpha: 0.6))),
                              ],
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => _showAddOrEditGoalDialog(existingGoal: g),
                              child: Padding(padding: const EdgeInsets.all(4.0), child: Icon(Icons.edit_outlined, size: 18, color: theme.text)),
                            ),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: () => _confirmDeleteGoal(g),
                              child: Padding(padding: const EdgeInsets.all(4.0), child: Icon(Icons.delete_outline, size: 18, color: Colors.red.shade700)),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Progress Bar
                    Container(
                      height: 12,
                      decoration: BoxDecoration(color: theme.background, border: Border.all(color: theme.border, width: 2)),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: ratio.clamp(0.0, 1.0),
                        child: Container(color: isCompleted ? theme.primary : theme.secondary),
                      ),
                    ),
                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${currencyFormat.format(g.currentAmount)} / ${currencyFormat.format(g.targetAmount)} ($gPercent%)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: theme.text.withValues(alpha: 0.8))),
                        Text(
                          isCompleted ? 'GOAL ACHIEVED!'.tr(context) : '${'Needs'.tr(context)} ${currencyFormat.format(remainingNeeded)}',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: isCompleted ? Colors.green.shade800 : theme.text),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Action buttons (Deposit & Withdraw)
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _showDepositOrWithdrawDialog(g, isDeposit: true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              decoration: NeuTheme.neuDecoration(context, color: theme.primary, offset: const Offset(1.5, 1.5)),
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_circle_outline, size: 14, color: theme.text),
                                  const SizedBox(width: 4),
                                  Text('+ Deposit'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _showDepositOrWithdrawDialog(g, isDeposit: false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(1.5, 1.5)),
                              alignment: Alignment.center,
                              child: Text('Withdraw'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
