import 'package:flutter/material.dart';
import 'package:foodcourt_bacalov/theme/colors.dart';

class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key});
  final String status;
  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      'Принят' => (const Color(0xffe3ecff), const Color(0xff2f5bd3)),
      'Готовится' => (const Color(0xfffff0e0), const Color(0xffc76a12)),
      'Готов' => (greenSoft, green),
      'Выдан' => (const Color(0xffeeeeee), muted),
      'Отменён' => (const Color(0xffffe6e6), const Color(0xffc23b3b)),
      _ => (const Color(0xffeeeeee), ink),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w700,
          fontSize: 12.5,
        ),
      ),
    );
  }
}
