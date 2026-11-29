import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../models/wallet.dart';
import '../providers/transaction_provider.dart';
import '../providers/wallet_provider.dart';
import '../providers/backup_provider.dart';
import '../theme/neubrutalism_theme.dart';
import '../widgets/neu_card.dart';
import '../widgets/neu_calculator_sheet.dart';
import '../utils/translations.dart';
import '../utils/haptic_helper.dart';

class AddTransactionScreen extends StatefulWidget {
  final TransactionModel? existingTransaction;
  final String? defaultType;
  
  const AddTransactionScreen({super.key, this.existingTransaction, this.defaultType});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  late DateTime _selectedDate;
  late String _type;
  String? _category;
  List<String> _categories = [];
  
  int? _walletId;
  int? _toWalletId;
  List<WalletModel> _wallets = [];

  @override
  void initState() {
    super.initState();
    if (widget.existingTransaction != null) {
      _selectedDate = widget.existingTransaction!.date;
      _type = widget.existingTransaction!.type;
      _category = widget.existingTransaction!.category;
      final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: '', decimalDigits: 0);
      _amountController.text = currencyFormat.format(widget.existingTransaction!.amount).trim();
      _notesController.text = widget.existingTransaction!.notes;
    } else {
      _selectedDate = DateTime.now();
      _type = widget.defaultType ?? 'Expense';
    }
    _loadCategories();
    _loadWallets();
  }

  Future<void> _loadWallets() async {
    final provider = Provider.of<WalletProvider>(context, listen: false);
    if (provider.wallets.isEmpty) {
      await provider.fetchWallets();
    }
    setState(() {
      _wallets = provider.wallets;
      if (widget.existingTransaction != null) {
        _walletId = widget.existingTransaction!.walletId;
      }
      if (_walletId == null && _wallets.isNotEmpty) {
        _walletId = _wallets.first.id;
        _toWalletId = _wallets.length > 1 ? _wallets[1].id : _wallets.first.id;
      }
    });
  }

  Future<void> _loadCategories() async {
    final provider = Provider.of<TransactionProvider>(context, listen: false);
    final cats = await provider.getCategories(_type);
    setState(() {
      _categories = cats;
      if (_category == null || !cats.contains(_category)) {
        _category = cats.isNotEmpty ? cats.first : null;
      }
    });
  }

  Future<void> _onTypeChanged(String newType) async {
    AppHaptics.selection();
    setState(() {
      _type = newType;
    });
    final provider = Provider.of<TransactionProvider>(context, listen: false);
    final cats = await provider.getCategories(newType);
    setState(() {
      _categories = cats;
      _category = cats.isNotEmpty ? cats.first : null;
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submitData() async {
    if (_formKey.currentState!.validate()) {
      if (_type != 'Transfer' && _category == null) {
        AppHaptics.error();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Please select a category'.tr(context))),
        );
        return;
      }
      
      final rawAmount = _amountController.text.replaceAll('.', '');
      if (rawAmount.isEmpty) {
        AppHaptics.error();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Please enter an amount'.tr(context))),
        );
        return;
      }
      final amount = double.parse(rawAmount);
      final notes = _notesController.text;

      final provider = Provider.of<TransactionProvider>(context, listen: false);

      if (_type == 'Transfer') {
        if (_walletId == _toWalletId) {
          AppHaptics.error();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Source and destination wallets must be different'.tr(context))),
          );
          return;
        }
        await provider.processTransfer(
          fromWalletId: _walletId!,
          toWalletId: _toWalletId!,
          amount: amount,
          date: _selectedDate,
          notes: notes,
        );
      } else {
        final tx = TransactionModel(
          id: widget.existingTransaction?.id,
          date: _selectedDate,
          type: _type,
          category: _category!,
          amount: amount,
          notes: notes,
          walletId: _walletId,
        );

        if (widget.existingTransaction != null) {
          await provider.updateTransaction(tx);
        } else {
          await provider.addTransaction(tx);
        }
      }
      
      if (mounted) {
        AppHaptics.success();
        Provider.of<WalletProvider>(context, listen: false).fetchWallets();
        Provider.of<BackupProvider>(context, listen: false).backupDatabase(silent: true);
        Navigator.pop(context);
      }
    }
  }

  Future<void> _presentDatePicker() async {
    final theme = NeuTheme.of(context);
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: theme.text,
              onPrimary: theme.primary,
              onSurface: theme.text,
            ),
          ),
          child: child!,
        );
      },
    );
    if (selected != null) {
      setState(() {
        _selectedDate = selected;
      });
    }
  }

  Future<void> _showAddCategoryDialog() async {
    final theme = NeuTheme.of(context);
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          side: BorderSide(color: theme.border, width: 3),
          borderRadius: BorderRadius.circular(0),
        ),
        title: Text('Add Category'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900)),
        content: Container(
          decoration: NeuTheme.neuDecoration(context, color: theme.surface),
          child: TextField(
            controller: controller,
            autofocus: true,
            style: const TextStyle(fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              hintText: 'Category name'.tr(context),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel'.tr(context), style: TextStyle(fontWeight: FontWeight.bold, color: theme.text)),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(ctx, controller.text.trim());
              }
            },
            child: Text('Add'.tr(context), style: TextStyle(fontWeight: FontWeight.bold, color: theme.text)),
          ),
        ],
      ),
    );

    if (result != null) {
      if (!mounted) return;
      final provider = Provider.of<TransactionProvider>(context, listen: false);
      await provider.addCategory(result, _type);
      final cats = await provider.getCategories(_type);
      setState(() {
        _categories = cats;
        _category = result;
      });
    }
  }

  void _openCalculatorModal() {
    final currentDigits = _amountController.text.replaceAll(RegExp(r'[^\d]'), '');
    final currentVal = double.tryParse(currentDigits) ?? 0.0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => NeuCalculatorSheet(
        initialValue: currentVal,
        onResult: (result) {
          final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: '', decimalDigits: 0);
          setState(() {
            _amountController.text = currencyFormat.format(result.toInt()).trim();
          });
        },
      ),
    );
  }

  void _addQuickAmount(double increment) {
    AppHaptics.light();
    final currentDigits = _amountController.text.replaceAll(RegExp(r'[^\d]'), '');
    final current = double.tryParse(currentDigits) ?? 0.0;
    final newTotal = (current + increment).toInt();
    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: '', decimalDigits: 0);
    setState(() {
      _amountController.text = currencyFormat.format(newTotal).trim();
    });
  }

  Widget _buildQuickIncrementChip(String label, double amount) {
    final theme = NeuTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: GestureDetector(
        onTap: () => _addQuickAmount(amount),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: NeuTheme.neuDecoration(context, color: theme.surface, offset: const Offset(2, 2)),
          child: Text(
            label,
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: theme.text),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = NeuTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingTransaction != null ? 'Edit Transaction'.tr(context) : 'Add Transaction'.tr(context)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: theme.border, height: 3),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'TYPE'.tr(context),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _onTypeChanged('Income'),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: NeuTheme.neuDecoration(context, 
                          color: _type == 'Income' ? theme.primary : theme.surface,
                          offset: _type == 'Income' ? const Offset(2, 2) : NeuTheme.shadowOffset,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.arrow_downward_rounded, size: 15, color: theme.text),
                            const SizedBox(width: 4),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('Income'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _onTypeChanged('Expense'),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: NeuTheme.neuDecoration(context, 
                          color: _type == 'Expense' ? theme.accent : theme.surface,
                          offset: _type == 'Expense' ? const Offset(2, 2) : NeuTheme.shadowOffset,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.arrow_upward_rounded, size: 15, color: theme.text),
                            const SizedBox(width: 4),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('Expense'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _onTypeChanged('Transfer'),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: NeuTheme.neuDecoration(context, 
                          color: _type == 'Transfer' ? theme.blue : theme.surface,
                          offset: _type == 'Transfer' ? const Offset(2, 2) : NeuTheme.shadowOffset,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.swap_horiz_rounded, size: 15, color: theme.text),
                            const SizedBox(width: 4),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('Transfer'.tr(context), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              Text(
                'DATE'.tr(context),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _presentDatePicker,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: NeuTheme.neuDecoration(context, color: theme.surface),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('EEEE, dd MMM yyyy').format(_selectedDate),
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: NeuTheme.neuDecoration(context, color: theme.blue, offset: const Offset(2, 2)),
                        child: Icon(Icons.calendar_today, color: theme.text, size: 18),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Text(
                (_type == 'Transfer' ? 'FROM WALLET' : 'WALLET').tr(context),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
              ),
              const SizedBox(height: 8),
              Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: NeuTheme.neuDecoration(context, color: theme.surface),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: _walletId,
                    isExpanded: true,
                    icon: Icon(Icons.arrow_drop_down, color: theme.text),
                    style: TextStyle(
                      color: theme.text,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                    hint: Text('Select wallet'.tr(context)),
                    onChanged: (int? newValue) {
                      setState(() {
                        _walletId = newValue;
                      });
                    },
                    items: _wallets.map<DropdownMenuItem<int>>((WalletModel w) {
                      return DropdownMenuItem<int>(
                        value: w.id,
                        child: Text(w.name.tr(context)),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              if (_type == 'Transfer') ...[
                Text(
                  'TO WALLET'.tr(context),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: NeuTheme.neuDecoration(context, color: theme.surface),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: _toWalletId,
                      isExpanded: true,
                      icon: Icon(Icons.arrow_drop_down, color: theme.text),
                      style: TextStyle(
                        color: theme.text,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                      hint: Text('Select destination'.tr(context)),
                      onChanged: (int? newValue) {
                        setState(() {
                          _toWalletId = newValue;
                        });
                      },
                      items: _wallets.map<DropdownMenuItem<int>>((WalletModel w) {
                        return DropdownMenuItem<int>(
                          value: w.id,
                          child: Text(w.name.tr(context)),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              if (_type != 'Transfer') ...[
                Text(
                  'CATEGORY'.tr(context),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: NeuTheme.neuDecoration(context, color: theme.surface),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _category,
                            isExpanded: true,
                            icon: Icon(Icons.arrow_drop_down, color: theme.text),
                            style: TextStyle(
                              color: theme.text,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                            hint: Text('Select category'.tr(context)),
                            onChanged: (String? newValue) {
                              setState(() {
                                _category = newValue;
                              });
                            },
                            items: _categories.map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value.tr(context)),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: _showAddCategoryDialog,
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: NeuTheme.neuDecoration(context, color: theme.purple),
                        child: Icon(Icons.add, color: theme.text, size: 24),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'AMOUNT'.tr(context),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
                  ),
                  GestureDetector(
                    onTap: _openCalculatorModal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.calculate_outlined, size: 16, color: theme.text),
                        const SizedBox(width: 4),
                        Text(
                          'Calculator'.tr(context),
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Builder(
                builder: (context) {
                  final walletProvider = Provider.of<WalletProvider>(context, listen: false);
                  final selectedWallet = walletProvider.getWalletById(_walletId);
                  final currencySymbol = selectedWallet?.currency ?? 'Rp';
                  return Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: NeuTheme.neuDecoration(context, color: theme.surface),
                          child: TextFormField(
                            controller: _amountController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [_RupiahInputFormatter()],
                            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: theme.text),
                            decoration: InputDecoration(
                              prefixText: '$currencySymbol  ',
                              prefixStyle: TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: theme.text),
                              hintText: '0',
                              hintStyle: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w900, fontSize: 24),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            ),
                            validator: (val) {
                              if (val == null || val.isEmpty) return 'Enter amount'.tr(context);
                              final raw = val.replaceAll('.', '');
                              if (double.tryParse(raw) == null) return 'Enter a valid number'.tr(context);
                              return null;
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: _openCalculatorModal,
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: NeuTheme.neuDecoration(context, color: theme.secondary),
                          child: Center(
                            child: Icon(Icons.calculate, color: theme.text, size: 28),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 10),

              // Quick increment chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildQuickIncrementChip('+10 rb', 10000),
                    _buildQuickIncrementChip('+20 rb', 20000),
                    _buildQuickIncrementChip('+50 rb', 50000),
                    _buildQuickIncrementChip('+100 rb', 100000),
                    _buildQuickIncrementChip('+500 rb', 500000),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Notes
              Text(
                'NOTES (optional)'.tr(context),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: NeuTheme.neuDecoration(context, color: theme.surface),
                child: TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  style: TextStyle(fontWeight: FontWeight.w600, color: theme.text),
                  decoration: InputDecoration(
                    hintText: 'Add a note...'.tr(context),
                    hintStyle: const TextStyle(color: Colors.grey),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Submit Button
              GestureDetector(
                onTap: _submitData,
                child: NeuCard(
                  color: theme.secondary,
                  shadowOffset: NeuTheme.shadowOffsetLarge,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.save, color: theme.text, size: 22),
                        const SizedBox(width: 10),
                        Text(
                          widget.existingTransaction != null ? 'UPDATE TRANSACTION'.tr(context) : 'SAVE TRANSACTION'.tr(context),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Remove all non-digit characters
    final digits = newValue.text.replaceAll(RegExp(r'[^\d]'), '');

    if (digits.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    // Format with dot separators
    final formatted = _formatWithDots(digits);

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  String _formatWithDots(String digits) {
    final buffer = StringBuffer();
    final len = digits.length;
    for (int i = 0; i < len; i++) {
      if (i > 0 && (len - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
