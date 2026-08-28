import 'package:flutter/material.dart';
import '../theme/neubrutalism_theme.dart';

class NeuCard extends StatelessWidget {
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final Offset? shadowOffset;

  const NeuCard({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.padding = const EdgeInsets.all(16),
    this.shadowOffset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: NeuTheme.neuDecoration(
        context,
        color: color,
        offset: shadowOffset,
      ),
      padding: padding,
      child: child,
    );
  }
}
