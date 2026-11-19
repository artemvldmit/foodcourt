import 'dart:math' as math;
import 'package:flutter/material.dart';

class FadeInUp extends StatelessWidget {
  const FadeInUp({super.key, required this.child, this.index = 0});
  final Widget child;
  final int index;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(milliseconds: 320 + 60 * math.min(index, 8)),
    curve: Curves.easeOutCubic,
    builder:
        (c, v, child) => Opacity(
          opacity: v.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - v)),
            child: child,
          ),
        ),
    child: child,
  );
}
