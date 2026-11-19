import 'package:flutter/material.dart';
import 'package:foodcourt_bacalov/theme/colors.dart';

class EmojiTile extends StatelessWidget {
  const EmojiTile({
    super.key,
    required this.emoji,
    required this.category,
    this.size = 56,
  });
  final String emoji, category;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: tint(category),
      borderRadius: BorderRadius.circular(size * 0.3),
    ),
    child: Text(emoji, style: TextStyle(fontSize: size * 0.5)),
  );
}
