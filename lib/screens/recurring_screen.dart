import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/recurring.dart';
import '../providers/recurring_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/wallet_provider.dart';
import '../theme/neubrutalism_theme.dart';
import '../widgets/neu_card.dart';
import '../widgets/neu_switch.dart';
import '../utils/translations.dart';

class RecurringScreen extends StatefulWidget {
  const RecurringScreen({super.key});

  @override
  State<RecurringScreen> createState() => _RecurringScreenState();
}

class _RecurringScreenState extends State<RecurringScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<RecurringProvider>(context, listen: false).fetchRecurring();
    });
  }

  void _showAddOrEditRecurringDialog({RecurringModel? existingItem}) async {
    final theme = NeuTheme.of(context);
    final recurringProvider = Provider.of<RecurringProvider>(context, listen: false);
    final txProvider = Provider.of<TransactionProvider>(context, listen: false);
    final walletProvider = Provider.of<WalletProvider>(context, listen: false);

    String type = existingItem?.type ?? 'Expense';
    final categories = await txProvider.getCategories(type);
    if (!mounted) return;

    final titleController = TextEditingController(text: existingItem?.title ?? '');
    final amountController = TextEditingController(
      text: existingItem != null ? existingItem.amount.toInt().toString() : '',
    );
    final notesController = TextEditingController(text: existingItem?.notes ?? '');
    String category = existingItem?.category ?? (categories.isNotEmpty ? categories.first : 'Bills');
    int walletId = existingItem?.walletId ?? (walletProvider.wallets.isNotEmpty ? walletProvider.wallets.first.id! : 1);
    String frequency = existingItem?.frequency ?? 'monthly';
    int dueDay = existingItem?.dueDay ?? 1;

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
                existingItem != null ? 'Edit Subscription'.tr(context) : 'Add Subscription'.tr(context),
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text('NAME / SERVICE'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    const SizedBox(height: 6),
                    Container(
                      decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(2, 2)),
                      child: TextField(
                        controller: titleController,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        decoration: InputDecoration(
                          hintText: 'e.g. Netflix, Wifi, Kost'.tr(context),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Amount
                    Text('AMOUNT'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    const SizedBox(height: 6),
                    Container(
                      decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(2, 2)),
                      child: TextField(
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        decoration: const InputDecoration(
                          hintText: 'e.g. 150000',
                          prefixText: 'Rp ',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Type
                    Text('TYPE'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              setDialogState(() => type = 'Expense');
                              final cats = await txProvider.getCategories('Expense');
                              setDialogState(() {
                                if (cats.isNotEmpty) category = cats.first;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: NeuTheme.neuDecoration(
                                context,
                                color: type == 'Expense' ? theme.accent : theme.surface,
                                offset: type == 'Expense' ? const Offset(2, 2) : NeuTheme.shadowOffset,
                              ),
                              alignment: Alignment.center,
                              child: Text('Expense'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              setDialogState(() => type = 'Income');
                              final cats = await txProvider.getCategories('Income');
                              setDialogState(() {
                                if (cats.isNotEmpty) category = cats.first;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: NeuTheme.neuDecoration(
                                context,
                                color: type == 'Income' ? theme.primary : theme.surface,
                                offset: type == 'Income' ? const Offset(2, 2) : NeuTheme.shadowOffset,
                              ),
                              alignment: Alignment.center,
                              child: Text('Income'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Due Day
                    Text('RECURRING DATE / DAY'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(2, 2)),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: dueDay,
                          isExpanded: true,
                          items: List.generate(31, (i) => i + 1).map((d) {
                            return DropdownMenuItem(
                              value: d,
                              child: Text('${'Every day'.tr(context)} $d', style: const TextStyle(fontWeight: FontWeight.bold)),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setDialogState(() => dueDay = val);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Category
                    Text('CATEGORY'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(2, 2)),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: categories.contains(category) ? category : (categories.isNotEmpty ? categories.first : null),
                          isExpanded: true,
                          items: categories.map((cat) {
                            return DropdownMenuItem(
                              value: cat,
                              child: Text(cat.tr(context), style: const TextStyle(fontWeight: FontWeight.bold)),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setDialogState(() => category = val);
                          },
                        ),
                      ),
                    ),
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
                    final title = titleController.text.trim();
                    final parsed = double.tryParse(amountController.text.replaceAll('.', '').trim());
                    if (title.isEmpty || parsed == null || parsed <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Please enter valid name and amount'.tr(context))),
                      );
                      return;
                    }

                    // Next due date calculation
                    final now = DateTime.now();
                    DateTime nextDate = DateTime(now.year, now.month, dueDay);
                    if (nextDate.isBefore(now)) {
                      nextDate = DateTime(now.year, now.month + 1, dueDay);
                    }

                    if (existingItem != null) {
                      final updated = existingItem.copyWith(
                        title: title,
                        amount: parsed,
                        type: type,
                        category: category,
                        walletId: walletId,
                        frequency: frequency,
                        dueDay: dueDay,
                        notes: notesController.text.trim(),
                      );
                      await recurringProvider.updateRecurring(updated);
                    } else {
                      final newItem = RecurringModel(
                        title: title,
                        amount: parsed,
                        type: type,
                        category: category,
                        walletId: walletId,
                        frequency: frequency,
                        dueDay: dueDay,
                        nextDueDate: nextDate,
                        notes: notesController.text.trim(),
                      );
                      await recurringProvider.addRecurring(newItem);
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
            );
          },
        );
      },
    );
  }

  void _postTransactionNow(RecurringModel item) async {
    final theme = NeuTheme.of(context);
    final txProvider = Provider.of<TransactionProvider>(context, listen: false);
    final recurringProvider = Provider.of<RecurringProvider>(context, listen: false);
    final walletProvider = Provider.of<WalletProvider>(context, listen: false);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          side: BorderSide(color: theme.border, width: 3),
          borderRadius: BorderRadius.circular(0),
        ),
        title: Text('Post Transaction?'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900)),
        content: Text('${'Record'.tr(context)} "${item.title}" ${'into transactions now and advance due date?'.tr(context)}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel'.tr(context), style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Confirm'.tr(context), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await recurringProvider.postTransaction(item, txProvider);
      await walletProvider.fetchWallets();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Transaction recorded!'.tr(context))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = NeuTheme.of(context);
    final recurringProvider = Provider.of<RecurringProvider>(context);
    final walletProvider = Provider.of<WalletProvider>(context);

    final currencySymbol = walletProvider.wallets.isNotEmpty ? walletProvider.wallets.first.currency : 'Rp';
    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: '$currencySymbol ', decimalDigits: 0);

    final monthlyCommitment = recurringProvider.monthlyCommitment;

    return Scaffold(
      appBar: AppBar(
        title: Text('Subscriptions & Bills'.tr(context)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: theme.border, height: 3),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Commitment Summary Card
          NeuCard(
            color: theme.secondary,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MONTHLY COMMITMENT'.tr(context).toUpperCase(),
                  style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    currencyFormat.format(monthlyCommitment),
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -1),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${recurringProvider.recurringList.where((r) => r.isActive).length} ${'active recurring items'.tr(context)}',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: theme.text.withValues(alpha: 0.7)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Section Title
          Text(
            'ACTIVE SUBSCRIPTIONS'.tr(context),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.5),
          ),
          const SizedBox(height: 12),

          // List
          if (recurringProvider.recurringList.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40.0),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: NeuTheme.neuDecoration(context, color: theme.surface),
                      child: Icon(Icons.repeat, size: 44, color: theme.text),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No subscriptions recorded'.tr(context),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap + to add recurring bills or salary'.tr(context),
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            )
          else
            ...recurringProvider.recurringList.map((item) {
              final dateFormat = DateFormat('dd MMM yyyy');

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
                                width: 38,
                                height: 38,
                                decoration: NeuTheme.neuDecoration(
                                  context,
                                  color: item.type == 'Income' ? theme.primary : theme.accent,
                                  offset: const Offset(1.5, 1.5),
                                ),
                                child: Center(
                                  child: Icon(
                                    item.type == 'Income' ? Icons.arrow_downward_rounded : Icons.repeat,
                                    size: 18,
                                    color: theme.text,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                                  ),
                                  Text(
                                    '${item.category.tr(context)} • ${'Day'.tr(context)} ${item.dueDay}',
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: theme.text.withValues(alpha: 0.6)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          NeuSwitch(
                            value: item.isActive,
                            activeColor: theme.primary,
                            onChanged: (val) {
                              if (item.id != null) recurringProvider.toggleActive(item.id!);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Amount'.tr(context), style: TextStyle(fontSize: 10, color: theme.text.withValues(alpha: 0.6), fontWeight: FontWeight.bold)),
                              Text(currencyFormat.format(item.amount), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('Next Due'.tr(context), style: TextStyle(fontSize: 10, color: theme.text.withValues(alpha: 0.6), fontWeight: FontWeight.bold)),
                              Text(dateFormat.format(item.nextDueDate), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Actions
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _postTransactionNow(item),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                decoration: NeuTheme.neuDecoration(context, color: theme.primary, offset: const Offset(1.5, 1.5)),
                                alignment: Alignment.center,
                                child: Text('Record to Ledger Now'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => _showAddOrEditRecurringDialog(existingItem: item),
                            child: Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Icon(Icons.edit_outlined, size: 18, color: theme.text),
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () {
                              if (item.id != null) recurringProvider.deleteRecurring(item.id!);
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Icon(Icons.delete_outline, size: 18, color: Colors.red.shade700),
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
      ),
      floatingActionButton: Container(
        decoration: NeuTheme.neuDecoration(context, color: theme.secondary, offset: NeuTheme.shadowOffset),
        child: FloatingActionButton(
          onPressed: () => _showAddOrEditRecurringDialog(),
          backgroundColor: theme.secondary,
          elevation: 0,
          shape: const RoundedRectangleBorder(),
          child: Icon(Icons.add, size: 30, color: theme.text),
        ),
      ),
    );
  }
}
