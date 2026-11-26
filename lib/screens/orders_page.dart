import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:foodcourt_bacalov/state/food_state.dart';
import 'package:foodcourt_bacalov/theme/colors.dart';
import 'package:foodcourt_bacalov/utils/format.dart';
import 'package:foodcourt_bacalov/widgets/page_header.dart';
import 'package:foodcourt_bacalov/widgets/empty_state.dart';
import 'package:foodcourt_bacalov/widgets/fade_in_up.dart';
import 'package:foodcourt_bacalov/widgets/order_card.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});
  @override
  Widget build(BuildContext c) {
    final s = c.watch<FoodState>();
    final orders = s.orderList;
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: green,
        onRefresh: s.refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: PageHeader(
                'Мои заказы',
                subtitle:
                    orders.isEmpty
                        ? null
                        : '${orders.length} ${plural(orders.length, 'заказ', 'заказа', 'заказов')}',
              ),
            ),
            if (orders.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  emoji: '🧾',
                  title: 'Заказов пока нет',
                  subtitle:
                      'Оформите первый заказ — он появится здесь со статусом и временем выдачи',
                  action: FilledButton.tonalIcon(
                    onPressed: () => c.go('/menu'),
                    icon: const Icon(Icons.restaurant_menu),
                    label: const Text('Выбрать блюда'),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                sliver: SliverList.separated(
                  itemCount: orders.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder:
                      (_, i) => FadeInUp(
                        key: ValueKey(orders[i].id),
                        index: i,
                        child: OrderCard(order: orders[i]),
                      ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
