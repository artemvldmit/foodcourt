import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:foodcourt_bacalov/state/food_state.dart';
import 'package:foodcourt_bacalov/theme/colors.dart';
import 'package:foodcourt_bacalov/utils/format.dart';
import 'package:foodcourt_bacalov/theme/theme.dart';
import 'package:foodcourt_bacalov/app/router.dart';
import 'package:foodcourt_bacalov/widgets/bottom_panel.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});
  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final comment = TextEditingController();
  String time = '12:00';
  bool busy = false;
  final slots = [
    for (var h = 9; h <= 17; h++)
      for (final m in const ['00', '30'])
        if (h < 17 || m == '00') '${h.toString().padLeft(2, '0')}:$m',
  ];

  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final s = context.read<FoodState>();
    final messenger = ScaffoldMessenger.of(context);
    if (s.lines.isEmpty) {
      messenger.showSnackBar(const SnackBar(content: Text('Корзина пуста')));
      return;
    }
    setState(() => busy = true);
    try {
      await s.checkout(time, comment.text.trim());
      if (!mounted) return;
      HapticFeedback.heavyImpact();
      context.go('/orders');
      final pickup = time;
      Future.delayed(const Duration(milliseconds: 380), () {
        final ctx = rootNavigatorKey.currentContext;
        if (ctx != null && ctx.mounted) showOrderSuccess(ctx, pickup);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => busy = false);
      messenger.showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Widget sectionTitle(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Icon(icon, size: 20, color: green),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: ink,
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext c) {
    final s = c.watch<FoodState>();
    final lines = s.lines;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => c.pop(),
        ),
        title: const Text('Оформление заказа'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          sectionTitle(Icons.schedule, 'Время получения'),
          const Text(
            'Столовая выдаёт заказы с 09:00 до 17:00',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final x in slots)
                GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => time = x);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 76,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: x == time ? green : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: x == time ? green : const Color(0xffe6e2d8),
                      ),
                    ),
                    child: Text(
                      x,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: x == time ? Colors.white : ink,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 26),
          sectionTitle(Icons.chat_bubble_outline, 'Комментарий'),
          TextField(
            controller: comment,
            maxLength: 120,
            maxLines: 2,
            minLines: 1,
            decoration: const InputDecoration(
              fillColor: Colors.white,
              hintText: 'Например: без лука, приборы не нужны',
            ),
          ),
          const SizedBox(height: 14),
          sectionTitle(Icons.receipt_long_outlined, 'Ваш заказ'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: cardShadow,
            ),
            child: Column(
              children: [
                if (lines.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'Корзина пуста',
                      style: TextStyle(color: muted),
                    ),
                  ),
                for (final l in lines)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l.name,
                            style: const TextStyle(color: ink),
                          ),
                        ),
                        Text(
                          '× ${l.quantity}',
                          style: const TextStyle(color: muted),
                        ),
                        const SizedBox(width: 14),
                        SizedBox(
                          width: 64,
                          child: Text(
                            lei(l.price * l.quantity),
                            textAlign: TextAlign.right,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                const Divider(height: 24),
                Row(
                  children: [
                    const Text('Получение', style: TextStyle(color: muted)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'сегодня в $time',
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomPanel(
        child: FilledButton(
          onPressed: busy ? null : submit,
          child:
              busy
                  ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                  : Text('Подтвердить · ${lei(s.total)}'),
        ),
      ),
    );
  }
}

void showOrderSuccess(BuildContext context, String time) => showGeneralDialog(
  context: context,
  barrierDismissible: true,
  barrierLabel: 'Закрыть',
  barrierColor: Colors.black38,
  transitionDuration: const Duration(milliseconds: 320),
  transitionBuilder:
      (c, a, _, child) => FadeTransition(
        opacity: a,
        child: ScaleTransition(
          scale: CurvedAnimation(parent: a, curve: Curves.easeOutBack),
          child: child,
        ),
      ),
  pageBuilder:
      (c, _, _) => Center(
        child: Container(
          margin: const EdgeInsets.all(32),
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Material(
            color: Colors.transparent,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.elasticOut,
                  builder:
                      (_, v, child) => Transform.scale(scale: v, child: child),
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: const BoxDecoration(
                      color: green,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 48,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Заказ принят!',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Заберите его сегодня в $time\nна стойке выдачи',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: muted, height: 1.45),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(c).pop(),
                    child: const Text('Отлично'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
);
