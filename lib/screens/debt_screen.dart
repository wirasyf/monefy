import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../models/debt.dart';
import '../models/transaction.dart';
import '../providers/debt_provider.dart';
import '../providers/wallet_provider.dart';
import '../providers/transaction_provider.dart';
import '../theme/neubrutalism_theme.dart';
import '../widgets/neu_card.dart';
import '../utils/translations.dart';
import '../utils/haptic_helper.dart';

class DebtScreen extends StatefulWidget {
  const DebtScreen({super.key});

  @override
  State<DebtScreen> createState() => _DebtScreenState();
}

class _DebtScreenState extends State<DebtScreen> {
  String _filter = 'All'; // 'All', 'Piutang', 'Hutang', 'Paid'

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DebtProvider>(context, listen: false).fetchDebts();
    });
  }

  void _showAddOrEditDebtDialog({DebtModel? existingDebt}) async {
    final theme = NeuTheme.of(context);
    final debtProvider = Provider.of<DebtProvider>(context, listen: false);
    final walletProvider = Provider.of<WalletProvider>(context, listen: false);
    final txProvider = Provider.of<TransactionProvider>(context, listen: false);

    String type = existingDebt?.type ?? 'Piutang';
    final nameController = TextEditingController(text: existingDebt?.personName ?? '');
    final amountController = TextEditingController(
      text: existingDebt != null ? existingDebt.amount.toInt().toString() : '',
    );
    final notesController = TextEditingController(text: existingDebt?.notes ?? '');
    final phoneController = TextEditingController(text: existingDebt?.phoneNumber ?? '');
    DateTime? dueDate = existingDebt?.dueDate;

    bool syncWithWallet = false;
    int? selectedWalletId = walletProvider.wallets.isNotEmpty ? walletProvider.wallets.first.id : null;

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final dateFormat = DateFormat('dd MMM yyyy');
            return AlertDialog(
              shape: RoundedRectangleBorder(
                side: BorderSide(color: theme.border, width: 3),
                borderRadius: BorderRadius.circular(0),
              ),
              backgroundColor: theme.surface,
              title: Text(
                existingDebt != null ? 'Edit Debt Record'.tr(context) : 'Add Debt / Loan'.tr(context),
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Type selector
                    Text('TYPE'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setDialogState(() => type = 'Piutang'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: NeuTheme.neuDecoration(
                                context,
                                color: type == 'Piutang' ? theme.primary : theme.surface,
                                offset: type == 'Piutang' ? const Offset(2, 2) : NeuTheme.shadowOffset,
                              ),
                              alignment: Alignment.center,
                              child: Text('They Owe Me (Piutang)'.tr(context), style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setDialogState(() => type = 'Hutang'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: NeuTheme.neuDecoration(
                                context,
                                color: type == 'Hutang' ? theme.accent : theme.surface,
                                offset: type == 'Hutang' ? const Offset(2, 2) : NeuTheme.shadowOffset,
                              ),
                              alignment: Alignment.center,
                              child: Text('I Owe (Hutang)'.tr(context), style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Name
                    Text('PERSON NAME'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    const SizedBox(height: 6),
                    Container(
                      decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(2, 2)),
                      child: TextField(
                        controller: nameController,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        decoration: InputDecoration(
                          hintText: 'e.g. Budi, John'.tr(context),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Amount
                    Text('TOTAL AMOUNT'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    const SizedBox(height: 6),
                    Container(
                      decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(2, 2)),
                      child: TextField(
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        decoration: const InputDecoration(
                          hintText: 'e.g. 500000',
                          prefixText: 'Rp ',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Due date
                    Text('DUE DATE (optional)'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: dueDate ?? DateTime.now().add(const Duration(days: 7)),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );
                        if (picked != null) {
                          setDialogState(() {
                            dueDate = picked;
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(2, 2)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              dueDate != null ? dateFormat.format(dueDate!) : 'Set due date'.tr(context),
                              style: TextStyle(fontWeight: FontWeight.bold, color: dueDate != null ? theme.text : Colors.grey),
                            ),
                            Icon(Icons.calendar_today, size: 18, color: theme.text),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Notes
                    Text('NOTES'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    const SizedBox(height: 6),
                    Container(
                      decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(2, 2)),
                      child: TextField(
                        controller: notesController,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        decoration: InputDecoration(
                          hintText: 'e.g. Pinjam buat servis motor'.tr(context),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                    ),

                    if (existingDebt == null && walletProvider.wallets.isNotEmpty) ...[
                      const SizedBox(height: 14),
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
                                type == 'Piutang'
                                    ? 'Deduct loan amount from wallet'.tr(context)
                                    : 'Add borrowed amount to wallet'.tr(context),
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
                    final name = nameController.text.trim();
                    final parsed = double.tryParse(amountController.text.replaceAll('.', '').trim());
                    if (name.isEmpty || parsed == null || parsed <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Please enter valid name and amount'.tr(context))),
                      );
                      return;
                    }

                    if (existingDebt != null) {
                      final updated = existingDebt.copyWith(
                        personName: name,
                        amount: parsed,
                        type: type,
                        dueDate: dueDate,
                        notes: notesController.text.trim(),
                        phoneNumber: phoneController.text.trim(),
                      );
                      await debtProvider.updateDebt(updated);
                    } else {
                      final newDebt = DebtModel(
                        personName: name,
                        amount: parsed,
                        type: type,
                        date: DateTime.now(),
                        dueDate: dueDate,
                        notes: notesController.text.trim(),
                        phoneNumber: phoneController.text.trim(),
                      );
                      await debtProvider.addDebt(newDebt);

                      if (syncWithWallet && selectedWalletId != null) {
                        final tx = TransactionModel(
                          date: DateTime.now(),
                          type: type == 'Piutang' ? 'Expense' : 'Income',
                          category: type == 'Piutang' ? 'Other' : 'Other',
                          amount: parsed,
                          notes: '[${type == 'Piutang' ? 'Pinjaman' : 'Hutang'}] ${newDebt.personName}',
                          walletId: selectedWalletId,
                        );
                        await txProvider.addTransaction(tx);
                        await walletProvider.fetchWallets();
                      }
                      AppHaptics.success();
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

  void _showRecordPaymentDialog(DebtModel debt) async {
    final theme = NeuTheme.of(context);
    final debtProvider = Provider.of<DebtProvider>(context, listen: false);
    final walletProvider = Provider.of<WalletProvider>(context, listen: false);
    final txProvider = Provider.of<TransactionProvider>(context, listen: false);
    final controller = TextEditingController(text: debt.remainingAmount.toInt().toString());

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
            title: Text('Record Payment'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${'Record payment for'.tr(context)} "${debt.personName}"',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(2, 2)),
                    child: TextField(
                      controller: controller,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      decoration: const InputDecoration(
                        prefixText: 'Rp ',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                  ),
                  if (walletProvider.wallets.isNotEmpty) ...[
                    const SizedBox(height: 14),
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
                              debt.type == 'Piutang'
                                  ? 'Deposit payment received into wallet'.tr(context)
                                  : 'Deduct payment made from wallet'.tr(context),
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
                  if (parsed != null && parsed > 0 && debt.id != null) {
                    await debtProvider.recordPayment(debt.id!, parsed);

                    if (syncWithWallet && selectedWalletId != null) {
                      final tx = TransactionModel(
                        date: DateTime.now(),
                        type: debt.type == 'Piutang' ? 'Income' : 'Expense',
                        category: debt.type == 'Piutang' ? 'Other' : 'Bills',
                        amount: parsed,
                        notes: '[${debt.type == 'Piutang' ? 'Pelunasan Piutang' : 'Bayar Hutang'}] ${debt.personName}',
                        walletId: selectedWalletId,
                      );
                      await txProvider.addTransaction(tx);
                      await walletProvider.fetchWallets();
                    }
                    AppHaptics.success();
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: NeuTheme.neuDecoration(context, color: theme.primary, offset: const Offset(2, 2)),
                  child: Text('Save Payment'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _sendReminder(DebtModel debt, String currencySymbol) {
    final dateFormat = DateFormat('dd MMM yyyy');
    final dueDateStr = debt.dueDate != null ? dateFormat.format(debt.dueDate!) : 'secepatnya';
    final remainingFormatted = '$currencySymbol ${NumberFormat.currency(locale: 'id_ID', symbol: '', decimalDigits: 0).format(debt.remainingAmount).trim()}';

    final text = 'Halo ${debt.personName}, sekadar pengingat terkait catatan ${debt.type} sebesar $remainingFormatted yang jatuh tempo pada $dueDateStr. Terima kasih! (Dicatat via Monefy)';
    Share.share(text, subject: 'Pengingat ${debt.type}');
  }

  @override
  Widget build(BuildContext context) {
    final theme = NeuTheme.of(context);
    final debtProvider = Provider.of<DebtProvider>(context);
    final walletProvider = Provider.of<WalletProvider>(context);

    final currencySymbol = walletProvider.wallets.isNotEmpty ? walletProvider.wallets.first.currency : 'Rp';
    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: '$currencySymbol ', decimalDigits: 0);

    final totalPiutang = debtProvider.totalPiutang;
    final totalHutang = debtProvider.totalHutang;

    List<DebtModel> filteredDebts = debtProvider.debts;
    if (_filter == 'Piutang') {
      filteredDebts = debtProvider.debts.where((d) => d.type == 'Piutang' && !d.isPaid).toList();
    } else if (_filter == 'Hutang') {
      filteredDebts = debtProvider.debts.where((d) => d.type == 'Hutang' && !d.isPaid).toList();
    } else if (_filter == 'Paid') {
      filteredDebts = debtProvider.debts.where((d) => d.isPaid).toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Debts & Loans'.tr(context)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: theme.border, height: 3),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Summary cards
          Row(
            children: [
              // Piutang
              Expanded(
                child: NeuCard(
                  color: theme.primary,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'THEY OWE ME'.tr(context).toUpperCase(),
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          currencyFormat.format(totalPiutang),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text('Piutang'.tr(context), style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: theme.text.withValues(alpha: 0.6))),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Hutang
              Expanded(
                child: NeuCard(
                  color: theme.accent,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'I OWE OTHERS'.tr(context).toUpperCase(),
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          currencyFormat.format(totalHutang),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text('Hutang'.tr(context), style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: theme.text.withValues(alpha: 0.6))),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Filter bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('All'.tr(context), 'All'),
                _buildFilterChip('Piutang'.tr(context), 'Piutang'),
                _buildFilterChip('Hutang'.tr(context), 'Hutang'),
                _buildFilterChip('Paid'.tr(context), 'Paid'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // List
          if (filteredDebts.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40.0),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: NeuTheme.neuDecoration(context, color: theme.surface),
                      child: Icon(Icons.handshake_outlined, size: 44, color: theme.text),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No debt records found'.tr(context),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
            )
          else
            ...filteredDebts.map((debt) {
              final isPiutang = debt.type == 'Piutang';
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
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: NeuTheme.neuDecoration(
                                  context,
                                  color: isPiutang ? theme.primary : theme.accent,
                                  offset: const Offset(1.5, 1.5),
                                ),
                                child: Text(
                                  debt.type.tr(context).toUpperCase(),
                                  style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                debt.personName,
                                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                              ),
                            ],
                          ),
                          // Status badge
                          GestureDetector(
                            onTap: () {
                              if (debt.id != null) {
                                debtProvider.togglePaidStatus(debt.id!);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: debt.isPaid ? theme.primary : Colors.transparent,
                                border: Border.all(color: theme.border, width: 1.5),
                              ),
                              child: Text(
                                debt.isPaid ? 'LUNAS'.tr(context) : 'BELUM LUNAS'.tr(context),
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                  color: debt.isPaid ? Colors.black : theme.text,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Amounts
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Total'.tr(context), style: TextStyle(fontSize: 10, color: theme.text.withValues(alpha: 0.6), fontWeight: FontWeight.bold)),
                              Text(currencyFormat.format(debt.amount), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('Remaining'.tr(context), style: TextStyle(fontSize: 10, color: theme.text.withValues(alpha: 0.6), fontWeight: FontWeight.bold)),
                              Text(
                                currencyFormat.format(debt.remainingAmount),
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                  color: debt.isPaid ? Colors.green.shade800 : Colors.red.shade800,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      if (debt.dueDate != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.calendar_today, size: 12, color: theme.text.withValues(alpha: 0.6)),
                            const SizedBox(width: 4),
                            Text(
                              '${'Due'.tr(context)}: ${dateFormat.format(debt.dueDate!)}',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: theme.text.withValues(alpha: 0.7)),
                            ),
                          ],
                        ),
                      ],

                      if (debt.notes.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          debt.notes,
                          style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: theme.text.withValues(alpha: 0.7)),
                        ),
                      ],
                      const SizedBox(height: 12),

                      // Action buttons
                      Row(
                        children: [
                          if (!debt.isPaid) ...[
                            // Record payment button
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _showRecordPaymentDialog(debt),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                  decoration: NeuTheme.neuDecoration(context, color: theme.secondary, offset: const Offset(1.5, 1.5)),
                                  alignment: Alignment.center,
                                  child: Text('Pay / Installment'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Send reminder button
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _sendReminder(debt, currencySymbol),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                  decoration: NeuTheme.neuDecoration(context, color: theme.primary, offset: const Offset(1.5, 1.5)),
                                  alignment: Alignment.center,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.send_rounded, size: 12, color: theme.text),
                                      const SizedBox(width: 4),
                                      Text('Reminder'.tr(context), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          GestureDetector(
                            onTap: () => _showAddOrEditDebtDialog(existingDebt: debt),
                            child: Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Icon(Icons.edit_outlined, size: 18, color: theme.text),
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () {
                              if (debt.id != null) debtProvider.deleteDebt(debt.id!);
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
          onPressed: () => _showAddOrEditDebtDialog(),
          backgroundColor: theme.secondary,
          elevation: 0,
          shape: const RoundedRectangleBorder(),
          child: Icon(Icons.add, size: 30, color: theme.text),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final theme = NeuTheme.of(context);
    final isSelected = _filter == value;

    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: GestureDetector(
        onTap: () => setState(() => _filter = value),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: NeuTheme.neuDecoration(
            context,
            color: isSelected ? theme.primary : theme.surface,
            offset: isSelected ? const Offset(2, 2) : NeuTheme.shadowOffset,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 11,
              color: isSelected ? Colors.white : theme.text,
            ),
          ),
        ),
      ),
    );
  }
}
