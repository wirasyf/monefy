import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/neubrutalism_theme.dart';
import '../utils/translations.dart';
import '../utils/haptic_helper.dart';

class NeuCalculatorSheet extends StatefulWidget {
  final double initialValue;
  final ValueChanged<double> onResult;

  const NeuCalculatorSheet({
    super.key,
    required this.initialValue,
    required this.onResult,
  });

  @override
  State<NeuCalculatorSheet> createState() => _NeuCalculatorSheetState();
}

class _NeuCalculatorSheetState extends State<NeuCalculatorSheet> {
  String _expression = '';
  String _displayResult = '';

  @override
  void initState() {
    super.initState();
    if (widget.initialValue > 0) {
      final initialInt = widget.initialValue.toInt();
      _expression = initialInt.toString();
      _displayResult = _formatNumber(widget.initialValue);
    } else {
      _expression = '0';
      _displayResult = '0';
    }
  }

  String _formatNumber(double val) {
    final format = NumberFormat.currency(locale: 'id_ID', symbol: '', decimalDigits: val % 1 == 0 ? 0 : 2);
    return format.format(val).trim();
  }

  void _onKeyPress(String key) {
    AppHaptics.medium();
    setState(() {
      if (key == 'C') {
        _expression = '0';
        _displayResult = '0';
      } else if (key == '⌫') {
        if (_expression.length > 1) {
          _expression = _expression.substring(0, _expression.length - 1);
        } else {
          _expression = '0';
        }
        _calculateSubtotal();
      } else if (key == '+' || key == '-' || key == '×' || key == '÷') {
        if (_expression.isNotEmpty) {
          final lastChar = _expression[_expression.length - 1];
          if ('+-×÷'.contains(lastChar)) {
            _expression = _expression.substring(0, _expression.length - 1) + key;
          } else {
            _expression += key;
          }
        }
      } else if (key == '000') {
        if (_expression != '0') {
          _expression += '000';
          _calculateSubtotal();
        }
      } else if (key == '.') {
        // Only add decimal if the current number segment doesn't already have one
        final parts = _expression.split(RegExp(r'[+\-×÷]'));
        final lastPart = parts.isNotEmpty ? parts.last : '';
        if (!lastPart.contains('.')) {
          if (_expression.isEmpty || '+-×÷'.contains(_expression[_expression.length - 1])) {
            _expression += '0.';
          } else {
            _expression += '.';
          }
          _calculateSubtotal();
        }
      } else {
        // Digits
        if (_expression == '0') {
          _expression = key;
        } else {
          _expression += key;
        }
        _calculateSubtotal();
      }
    });
  }

  void _calculateSubtotal() {
    try {
      final res = _eval(_expression);
      if (res != null) {
        _displayResult = _formatNumber(res);
      }
    } catch (_) {}
  }

  double? _eval(String expr) {
    if (expr.isEmpty) return 0;
    // Remove trailing operator if user hasn't typed next number
    String cleanExpr = expr;
    while (cleanExpr.isNotEmpty && '+-×÷'.contains(cleanExpr[cleanExpr.length - 1])) {
      cleanExpr = cleanExpr.substring(0, cleanExpr.length - 1);
    }
    if (cleanExpr.isEmpty) return 0;

    // Tokenize
    final tokens = <String>[];
    String currentNum = '';
    for (int i = 0; i < cleanExpr.length; i++) {
      final ch = cleanExpr[i];
      if ('+-×÷'.contains(ch)) {
        if (currentNum.isNotEmpty) {
          tokens.add(currentNum);
          currentNum = '';
        }
        tokens.add(ch);
      } else {
        currentNum += ch;
      }
    }
    if (currentNum.isNotEmpty) tokens.add(currentNum);

    if (tokens.isEmpty) return 0;

    // Sequential evaluation for simple, intuitive calculator behavior
    double result = double.tryParse(tokens[0]) ?? 0.0;
    for (int i = 1; i < tokens.length; i += 2) {
      if (i + 1 >= tokens.length) break;
      final op = tokens[i];
      final nextVal = double.tryParse(tokens[i + 1]) ?? 0.0;
      if (op == '+') result += nextVal;
      if (op == '-') result -= nextVal;
      if (op == '×') result *= nextVal;
      if (op == '÷') {
        if (nextVal != 0) result /= nextVal;
      }
    }
    return result;
  }

  void _applyResult() {
    AppHaptics.success();
    final finalVal = _eval(_expression) ?? 0.0;
    widget.onResult(finalVal);
    Navigator.pop(context);
  }

  Widget _buildButton(String label, {Color? color, int flex = 1}) {
    final theme = NeuTheme.of(context);
    final isOperator = '+-×÷'.contains(label);
    final isSpecial = label == 'C' || label == '⌫';

    Color btnColor = theme.surface;
    if (color != null) {
      btnColor = color;
    } else if (isOperator) {
      btnColor = theme.primary;
    } else if (isSpecial) {
      btnColor = theme.accent;
    }

    return Expanded(
      flex: flex,
      child: GestureDetector(
        onTap: () => _onKeyPress(label),
        child: Container(
          margin: const EdgeInsets.all(4),
          height: 52,
          decoration: NeuTheme.neuDecoration(context, color: btnColor, offset: const Offset(2, 2)),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: theme.text,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = NeuTheme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.surface,
        border: Border(top: BorderSide(color: theme.border, width: 3)),
      ),
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 24),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.calculate, size: 22, color: theme.text),
                    const SizedBox(width: 8),
                    Text(
                      'Calculator'.tr(context),
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.close, color: theme.text),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Display Screen
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: NeuTheme.neuDecoration(context, color: theme.background),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _expression,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.text.withValues(alpha: 0.6)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      '= $_displayResult',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: theme.text),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Keypad rows
            Row(
              children: [
                _buildButton('C'),
                _buildButton('⌫'),
                _buildButton('000'),
                _buildButton('÷'),
              ],
            ),
            Row(
              children: [
                _buildButton('7'),
                _buildButton('8'),
                _buildButton('9'),
                _buildButton('×'),
              ],
            ),
            Row(
              children: [
                _buildButton('4'),
                _buildButton('5'),
                _buildButton('6'),
                _buildButton('-'),
              ],
            ),
            Row(
              children: [
                _buildButton('1'),
                _buildButton('2'),
                _buildButton('3'),
                _buildButton('+'),
              ],
            ),
            Row(
              children: [
                _buildButton('0', flex: 1),
                _buildButton('.', flex: 1),
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: _applyResult,
                    child: Container(
                      margin: const EdgeInsets.all(4),
                      height: 52,
                      decoration: NeuTheme.neuDecoration(context, color: theme.secondary, offset: const Offset(2, 2)),
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check, size: 20, color: theme.text),
                            const SizedBox(width: 6),
                            Text(
                              'Done / Use Result'.tr(context),
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
