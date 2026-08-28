import 'package:flutter/material.dart';
import '../theme/neubrutalism_theme.dart';

class NeuButton extends StatefulWidget {
  final VoidCallback onPressed;
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;

  const NeuButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
  });

  @override
  State<NeuButton> createState() => _NeuButtonState();
}

class _NeuButtonState extends State<NeuButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = NeuTheme.of(context);
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        transform: Matrix4.translationValues(
          _isPressed ? NeuTheme.shadowOffset.dx : 0,
          _isPressed ? NeuTheme.shadowOffset.dy : 0,
          0,
        ),
        decoration: BoxDecoration(
          color: widget.color ?? theme.primary,
          border: Border.all(color: theme.border, width: NeuTheme.borderWidth),
          boxShadow: _isPressed
              ? []
              : [
                  BoxShadow(
                    color: theme.border,
                    offset: NeuTheme.shadowOffset,
                  ),
                ],
        ),
        padding: widget.padding,
        child: Center(child: widget.child),
      ),
    );
  }
}
