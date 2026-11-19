import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:foodcourt_bacalov/theme/colors.dart';

class QtyStepper extends StatelessWidget {
  const QtyStepper({
    super.key,
    required this.qty,
    required this.onAdd,
    required this.onRemove,
    this.light = false,
    this.compact = false,
  });
  final int qty;
  final VoidCallback onAdd;
  final VoidCallback? onRemove;
  final bool light, compact;
  @override
  Widget build(BuildContext context) {
    final fg = light ? green : Colors.white;
    final size = compact ? 30.0 : 44.0;
    Widget btn(IconData icon, VoidCallback? onTap) => SizedBox(
      width: size,
      height: size,
      child: InkResponse(
        onTap:
            onTap == null
                ? null
                : () {
                  HapticFeedback.lightImpact();
                  onTap();
                },
        radius: size / 2,
        child: Icon(
          icon,
          size: compact ? 17 : 22,
          color: onTap == null ? fg.withValues(alpha: 0.35) : fg,
        ),
      ),
    );
    return Container(
      decoration: BoxDecoration(
        color: light ? greenSoft : green,
        borderRadius: BorderRadius.circular(size),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn(Icons.remove_rounded, onRemove),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder:
                (child, a) => ScaleTransition(
                  scale: a,
                  child: FadeTransition(opacity: a, child: child),
                ),
            child: SizedBox(
              key: ValueKey(qty),
              width: compact ? 20 : 28,
              child: Text(
                '$qty',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: fg,
                  fontWeight: FontWeight.w800,
                  fontSize: compact ? 14 : 17,
                ),
              ),
            ),
          ),
          btn(Icons.add_rounded, onAdd),
        ],
      ),
    );
  }
}
