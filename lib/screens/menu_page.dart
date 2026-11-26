import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:foodcourt_bacalov/state/food_state.dart';
import 'package:foodcourt_bacalov/theme/colors.dart';
import 'package:foodcourt_bacalov/utils/format.dart';
import 'package:foodcourt_bacalov/theme/theme.dart';
import 'package:foodcourt_bacalov/widgets/empty_state.dart';
import 'package:foodcourt_bacalov/widgets/fade_in_up.dart';
import 'package:foodcourt_bacalov/widgets/dish_card.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});
  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  static const cats = {
    'Все': '🍽️',
    'Основное': '🍲',
    'Гарнир': '🥗',
    'Десерт': '🍰',
    'Напитки': '🥤',
  };
  final search = TextEditingController();
  String q = '', cat = 'Все';

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final s = c.watch<FoodState>();
    final list =
        s.menuItems
            .where(
              (x) =>
                  (cat == 'Все' || x.category == cat) &&
                  (q.isEmpty ||
                      x.name.toLowerCase().contains(q.toLowerCase()) ||
                      x.description.toLowerCase().contains(q.toLowerCase())),
            )
            .toList();
    final initial = s.userName.isEmpty ? 'Г' : s.userName[0].toUpperCase();
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: green,
        onRefresh: s.refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Привет, ${s.userName} 👋',
                            style: const TextStyle(color: muted, fontSize: 15),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Меню дня',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: ink,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => c.go('/profile'),
                      child: CircleAvatar(
                        radius: 23,
                        backgroundColor: green,
                        child: Text(
                          initial,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: _PromoBanner(),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: TextField(
                  controller: search,
                  onChanged: (v) => setState(() => q = v.trim()),
                  decoration: InputDecoration(
                    hintText: 'Найти блюдо',
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon:
                        q.isEmpty
                            ? null
                            : IconButton(
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                search.clear();
                                setState(() => q = '');
                              },
                            ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 64,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                  itemCount: cats.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final name = cats.keys.elementAt(i);
                    final sel = name == cat;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => cat = name);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOut,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: sel ? green : Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: sel ? null : cardShadow,
                        ),
                        child: Text(
                          '${cats[name]}  $name',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: sel ? Colors.white : ink,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                child: Row(
                  children: [
                    Text(
                      cat == 'Все' ? 'Все блюда' : cat,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: ink,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${list.length} ${plural(list.length, 'блюдо', 'блюда', 'блюд')}',
                      style: const TextStyle(color: muted),
                    ),
                  ],
                ),
              ),
            ),
            if (list.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  emoji: '🔍',
                  title: 'Ничего не нашлось',
                  subtitle: 'Попробуйте другой запрос или категорию',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 240,
                  ),
                  itemCount: list.length,
                  itemBuilder:
                      (_, i) => FadeInUp(
                        key: ValueKey('$cat|$q|${list[i].id}'),
                        index: i,
                        child: DishCard(item: list[i]),
                      ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [green, Color(0xff4b9670)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Обед без очереди',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Закажите заранее и заберите в удобное время',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.schedule, size: 15, color: Colors.white),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Выдача 09:00–17:00',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Text('🍱', style: TextStyle(fontSize: 64)),
      ],
    ),
  );
}
