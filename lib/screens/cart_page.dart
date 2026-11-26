import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:foodcourt_bacalov/data/models.dart';
import 'package:foodcourt_bacalov/state/food_state.dart';
import 'package:foodcourt_bacalov/theme/colors.dart';
import 'package:foodcourt_bacalov/utils/format.dart';
import 'package:foodcourt_bacalov/theme/theme.dart';
import 'package:foodcourt_bacalov/widgets/page_header.dart';
import 'package:foodcourt_bacalov/widgets/empty_state.dart';
import 'package:foodcourt_bacalov/widgets/fade_in_up.dart';
import 'package:foodcourt_bacalov/widgets/qty_stepper.dart';
import 'package:foodcourt_bacalov/widgets/emoji_tile.dart';
import 'package:foodcourt_bacalov/widgets/bottom_panel.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});
  @override
  Widget build(BuildContext c) {
    final s = c.watch<FoodState>();
    final lines = s.lines;
    if (lines.isEmpty) {
      return SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PageHeader('Корзина'),
            Expanded(
              child: EmptyState(
                emoji: '🧺',
                title: 'Корзина пуста',
                subtitle:
                    'Добавьте блюда из меню — мы приготовим их к нужному времени',
                action: FilledButton.tonalIcon(
                  onPressed: () => c.go('/menu'),
                  icon: const Icon(Icons.restaurant_menu),
                  label: const Text('Перейти в меню'),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            'Корзина',
            subtitle:
                '${s.cartCount} ${plural(s.cartCount, 'позиция', 'позиции', 'позиций')}',
            trailing: TextButton.icon(
              onPressed: () {
                HapticFeedback.mediumImpact();
                s.clearCart();
              },
              icon: const Icon(Icons.delete_outline, size: 20),
              label: const Text('Очистить'),
              style: TextButton.styleFrom(foregroundColor: muted),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
              children: [
                for (final (i, l) in lines.indexed)
                  if (s.itemById(l.itemId) case final m?)
                    Padding(
                      key: ValueKey(l.itemId),
                      padding: const EdgeInsets.only(bottom: 10),
                      child: FadeInUp(
                        index: i,
                        child: Dismissible(
                          key: ValueKey('dismiss-${l.itemId}'),
                          direction: DismissDirection.endToStart,
                          onDismissed: (_) => s.removeAll(m),
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 24),
                            decoration: BoxDecoration(
                              color: const Color(0xffe25555),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.delete_outline,
                              color: Colors.white,
                            ),
                          ),
                          child: _CartTile(line: l, item: m),
                        ),
                      ),
                    ),
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    'Смахните позицию влево, чтобы удалить',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: muted, fontSize: 12.5),
                  ),
                ),
              ],
            ),
          ),
          BottomPanel(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Text(
                      'Итого',
                      style: TextStyle(fontSize: 16, color: muted),
                    ),
                    const Spacer(),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Text(
                        lei(s.total),
                        key: ValueKey(s.total),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: ink,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => c.push('/checkout'),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    iconAlignment: IconAlignment.end,
                    label: const Text('Оформить заказ'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({required this.line, required this.item});
  final OrderLine line;
  final MenuItem item;
  @override
  Widget build(BuildContext c) {
    final s = c.read<FoodState>();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: cardShadow,
      ),
      child: Row(
        children: [
          EmojiTile(emoji: item.imageUrl, category: item.category),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  lei(line.price * line.quantity),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: green,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          QtyStepper(
            qty: line.quantity,
            light: true,
            compact: true,
            onAdd: () => s.add(item),
            onRemove: () => s.remove(item),
          ),
        ],
      ),
    );
  }
}
