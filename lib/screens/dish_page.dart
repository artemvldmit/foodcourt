import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:foodcourt_bacalov/state/food_state.dart';
import 'package:foodcourt_bacalov/theme/colors.dart';
import 'package:foodcourt_bacalov/utils/format.dart';
import 'package:foodcourt_bacalov/widgets/empty_state.dart';
import 'package:foodcourt_bacalov/widgets/fade_in_up.dart';
import 'package:foodcourt_bacalov/widgets/qty_stepper.dart';
import 'package:foodcourt_bacalov/widgets/circle_icon_button.dart';
import 'package:foodcourt_bacalov/widgets/bottom_panel.dart';

class DishPage extends StatefulWidget {
  const DishPage({super.key, required this.id});
  final int id;
  @override
  State<DishPage> createState() => _DishPageState();
}

class _DishPageState extends State<DishPage> {
  int n = 1;

  Widget infoChip(IconData icon, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: green),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );

  @override
  Widget build(BuildContext c) {
    final s = c.watch<FoodState>();
    final m = s.itemById(widget.id);
    if (m == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          emoji: '🤷',
          title: 'Блюдо не найдено',
          subtitle: 'Возможно, его убрали из меню',
        ),
      );
    }
    final inCart = s.qty(m.id);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              height: 310,
              decoration: BoxDecoration(
                color: tint(m.category),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(40),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Stack(
                  children: [
                    Center(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.5, end: 1),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.elasticOut,
                        builder:
                            (_, v, child) =>
                                Transform.scale(scale: v, child: child),
                        child: Text(
                          m.imageUrl,
                          style: const TextStyle(fontSize: 128),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 14,
                      top: 10,
                      child: CircleIconButton(
                        icon: Icons.arrow_back_rounded,
                        onTap: () => c.pop(),
                      ),
                    ),
                    if (inCart > 0)
                      Positioned(
                        right: 14,
                        top: 14,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'В корзине: $inCart',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: green,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            sliver: SliverToBoxAdapter(
              child: FadeInUp(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: tint(m.category),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        m.category,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                          color: ink,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      m.name,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: ink,
                        height: 1.15,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      lei(m.price),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: green,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      m.description,
                      style: const TextStyle(
                        fontSize: 16,
                        color: muted,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        infoChip(Icons.timer_outlined, '~10 мин'),
                        infoChip(Icons.eco_outlined, 'Готовим сегодня'),
                        infoChip(Icons.storefront_outlined, 'Самовывоз'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomPanel(
        child: Row(
          children: [
            QtyStepper(
              qty: n,
              light: true,
              onAdd: () => setState(() => n++),
              onRemove: n > 1 ? () => setState(() => n--) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  s.add(m, n);
                  final router = GoRouter.of(c);
                  final messenger = ScaffoldMessenger.of(c);
                  c.pop();
                  messenger
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        duration: const Duration(milliseconds: 2500),
                        content: Text(
                          '${m.imageUrl}  ${m.name} × $n в корзине',
                        ),
                        action: SnackBarAction(
                          label: 'Открыть',
                          onPressed: () => router.go('/cart'),
                        ),
                      ),
                    );
                },
                child: Text('Добавить · ${lei(m.price * n)}'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
