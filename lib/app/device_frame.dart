import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:foodcourt_bacalov/state/food_state.dart';
import 'package:foodcourt_bacalov/theme/colors.dart';

class DeviceFrame extends StatelessWidget {
  const DeviceFrame({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final size = mq.size;
    if (size.width < 600) return child;
    const w = 412.0;
    final h = math.min(size.height - 40, 880.0);
    final phone = Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: const Color(0xff1d2521), width: 8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 50,
            offset: const Offset(0, 24),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: MediaQuery(
          data: mq.copyWith(
            size: Size(w - 16, h - 16),
            padding: EdgeInsets.zero,
            viewPadding: EdgeInsets.zero,
          ),
          child: child,
        ),
      ),
    );
    return Material(
      color: const Color(0xffe9e4d8),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (size.width >= 1000) ...[
              const _DemoSidePanel(),
              const SizedBox(width: 72),
            ],
            phone,
          ],
        ),
      ),
    );
  }
}

class _DemoSidePanel extends StatelessWidget {
  const _DemoSidePanel();
  @override
  Widget build(BuildContext context) {
    final s = context.watch<FoodState>();
    Widget feature(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: green),
          ),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(fontSize: 15, color: ink)),
        ],
      ),
    );
    return SizedBox(
      width: 320,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('🍱', style: TextStyle(fontSize: 44)),
          const SizedBox(height: 12),
          const Text(
            'FoodCourt Campus',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: ink,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Предзаказ обеда в столовой кампуса: выберите блюда, время выдачи и заберите заказ без очереди.',
            style: TextStyle(fontSize: 15, color: muted, height: 1.5),
          ),
          const SizedBox(height: 28),
          feature(Icons.restaurant_menu, 'Меню с поиском и категориями'),
          feature(Icons.shopping_bag_outlined, 'Корзина с сохранением'),
          feature(Icons.schedule, 'Выдача с 09:00 до 17:00'),
          feature(Icons.receipt_long_outlined, 'История и статусы заказов'),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: s.usesServer ? greenSoft : const Color(0xfffff1e4),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.circle,
                  size: 9,
                  color: s.usesServer ? green : accent,
                ),
                const SizedBox(width: 8),
                Text(
                  s.usesServer
                      ? 'REST API · SQLite · JWT'
                      : 'Демо-режим без сервера',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Bacalov Artiom · PAM, тема T4',
            style: TextStyle(color: muted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
