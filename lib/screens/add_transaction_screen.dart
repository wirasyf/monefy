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

  void _submitData() {
    if (_formKey.currentState!.validate()) {
      if (_type != 'Transfer' && _category == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a category')),
        );
        return;
      }
      
      final rawAmount = _amountController.text.replaceAll('.', '');
      final amount = double.parse(rawAmount);
      final notes = _notesController.text;

      final provider = Provider.of<TransactionProvider>(context, listen: false);

      if (_type == 'Transfer') {
        if (_walletId == _toWalletId) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Source and destination wallets must be different')),
          );
          return;
        }
        provider.processTransfer(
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
          provider.updateTransaction(tx);
        } else {
          provider.addTransaction(tx);
        }
      }
      
      Provider.of<BackupProvider>(context, listen: false).backupDatabase();
      Navigator.pop(context);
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
        title: const Text('Add Category', style: TextStyle(fontWeight: FontWeight.w900)),
        content: Container(
          decoration: NeuTheme.neuDecoration(context, color: theme.surface),
          child: TextField(
            controller: controller,
            autofocus: true,
            style: const TextStyle(fontWeight: FontWeight.w600),
            decoration: const InputDecoration(
              hintText: 'Category name',
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(fontWeight: FontWeight.bold, color: theme.text)),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(ctx, controller.text.trim());
              }
            },
            child: Text('Add', style: TextStyle(fontWeight: FontWeight.bold, color: theme.text)),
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

  @override
  Widget build(BuildContext context) {
    final theme = NeuTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingTransaction != null ? 'Edit Transaction' : 'Add Transaction'),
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
              // Type Toggle
              const Text(
                'TYPE',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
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
                            Icon(Icons.arrow_downward_rounded, size: 16, color: theme.text),
                            const SizedBox(width: 4),
                            const Text('Income', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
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
                            Icon(Icons.arrow_upward_rounded, size: 16, color: theme.text),
                            const SizedBox(width: 4),
                            const Text('Expense', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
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
                            Icon(Icons.swap_horiz_rounded, size: 16, color: theme.text),
                            const SizedBox(width: 4),
                            const Text('Transfer', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Date Picker
              const Text(
                'DATE',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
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

              // Wallet Dropdown
              Text(
                _type == 'Transfer' ? 'FROM WALLET' : 'WALLET',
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
                    hint: const Text('Select wallet'),
                    onChanged: (int? newValue) {
                      setState(() {
                        _walletId = newValue;
                      });
                    },
                    items: _wallets.map<DropdownMenuItem<int>>((WalletModel w) {
                      return DropdownMenuItem<int>(
                        value: w.id,
                        child: Text(w.name),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              if (_type == 'Transfer') ...[
                const Text(
                  'TO WALLET',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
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
                      hint: const Text('Select destination'),
                      onChanged: (int? newValue) {
                        setState(() {
                          _toWalletId = newValue;
                        });
                      },
                      items: _wallets.map<DropdownMenuItem<int>>((WalletModel w) {
                        return DropdownMenuItem<int>(
                          value: w.id,
                          child: Text(w.name),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Category Dropdown
              if (_type != 'Transfer') ...[
                const Text(
                  'CATEGORY',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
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
                            hint: const Text('Select category'),
                            onChanged: (String? newValue) {
                              setState(() {
                                _category = newValue;
                              });
                            },
                            items: _categories.map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Add Category Button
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

              // Amount
              const Text(
                'AMOUNT',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: NeuTheme.neuDecoration(context, color: theme.surface),
                child: TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [_RupiahInputFormatter()],
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: theme.text),
                  decoration: InputDecoration(
                    prefixText: 'Rp  ',
                    prefixStyle: TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: theme.text),
                    hintText: '0',
                    hintStyle: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w900, fontSize: 24),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Enter amount';
                    final raw = val.replaceAll('.', '');
                    if (double.tryParse(raw) == null) return 'Enter a valid number';
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 24),

              // Notes
              const Text(
                'NOTES (optional)',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: NeuTheme.neuDecoration(context, color: theme.surface),
                child: TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  style: TextStyle(fontWeight: FontWeight.w600, color: theme.text),
                  decoration: const InputDecoration(
                    hintText: 'Add a note...',
                    hintStyle: TextStyle(color: Colors.grey),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                          widget.existingTransaction != null ? 'UPDATE TRANSACTION' : 'SAVE TRANSACTION',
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
