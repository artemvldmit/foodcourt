import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:foodcourt_bacalov/state/food_state.dart';
import 'package:foodcourt_bacalov/theme/colors.dart';
import 'package:foodcourt_bacalov/utils/format.dart';
import 'package:foodcourt_bacalov/theme/theme.dart';
import 'package:foodcourt_bacalov/widgets/page_header.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext c) {
    final s = c.watch<FoodState>();
    final spent = s.orderList
        .where((o) => o.status != 'Отменён')
        .fold<double>(0, (a, o) => a + o.total);
    final initial = s.userName.isEmpty ? 'Г' : s.userName[0].toUpperCase();

    Widget stat(String value, String label) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );

    Widget tile(IconData icon, String title, String subtitle) => ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: greenSoft,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: green, size: 21),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w700, color: ink),
      ),
      subtitle: Text(subtitle, style: const TextStyle(color: muted)),
    );

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const PageHeader('Профиль'),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [greenDark, green, Color(0xff4b9670)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 38,
                  backgroundColor: Colors.white,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: green,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  s.userName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Студент кампуса',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      stat(
                        '${s.orderList.length}',
                        plural(
                          s.orderList.length,
                          'заказ',
                          'заказа',
                          'заказов',
                        ),
                      ),
                      stat(spent.toStringAsFixed(0), 'лей потрачено'),
                      stat('${s.cartCount}', 'в корзине'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: cardShadow,
            ),
            child: Column(
              children: [
                tile(Icons.schedule, 'Часы работы', 'Ежедневно, 09:00–17:00'),
                const Divider(height: 1, indent: 72),
                tile(
                  s.usesServer ? Icons.cloud_done_outlined : Icons.cloud_off,
                  'Режим работы',
                  s.usesServer
                      ? 'Подключено к серверу (REST API)'
                      : 'Демо-режим, данные на устройстве',
                ),
                const Divider(height: 1, indent: 72),
                tile(
                  Icons.info_outline,
                  'О приложении',
                  'Предзаказ обеда в столовой кампуса',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () async {
              await s.logout();
              if (c.mounted) c.go('/login');
            },
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Выйти из аккаунта'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xffc23b3b),
              side: const BorderSide(color: Color(0xffefc9c9)),
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'FoodCourt v1.1 · Bacalov Artiom',
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}
