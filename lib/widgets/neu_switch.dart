import 'package:flutter/material.dart';
import '../theme/neubrutalism_theme.dart';

class NeuSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color activeColor;

  const NeuSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = NeuTheme.of(context);
    
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 56,
        height: 32,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: value ? activeColor : theme.surface,
          border: Border.all(color: theme.border, width: 3),
          boxShadow: [
            BoxShadow(
              color: theme.border,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: value ? Colors.white : theme.text,
              border: Border.all(color: theme.border, width: 2),
            ),
          ),
        ),
      ),
    );
  }
}
