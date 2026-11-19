import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:foodcourt_bacalov/data/models.dart';
import 'package:foodcourt_bacalov/state/food_state.dart';
import 'package:foodcourt_bacalov/theme/colors.dart';
import 'package:foodcourt_bacalov/utils/format.dart';
import 'package:foodcourt_bacalov/theme/theme.dart';
import 'package:foodcourt_bacalov/widgets/qty_stepper.dart';

class DishCard extends StatelessWidget {
  const DishCard({super.key, required this.item});
  final MenuItem item;
  @override
  Widget build(BuildContext c) {
    final s = c.watch<FoodState>();
    final n = s.qty(item.id);
    final available = item.isAvailable;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: available ? () => c.push('/dish/${item.id}') : null,
          child: Opacity(
            opacity: available ? 1 : 0.55,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: tint(item.category),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        item.imageUrl,
                        style: const TextStyle(fontSize: 56),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                      height: 1.2,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    available ? item.category : 'Нет в наличии',
                    style: const TextStyle(color: muted, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 32,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            lei(item.price),
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: green,
                            ),
                          ),
                        ),
                        if (available)
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            transitionBuilder:
                                (child, a) => ScaleTransition(
                                  scale: a,
                                  child: FadeTransition(
                                    opacity: a,
                                    child: child,
                                  ),
                                ),
                            child:
                                n == 0
                                    ? Material(
                                      key: const ValueKey('add'),
                                      color: green,
                                      shape: const CircleBorder(),
                                      child: InkWell(
                                        customBorder: const CircleBorder(),
                                        onTap: () {
                                          HapticFeedback.lightImpact();
                                          s.add(item);
                                        },
                                        child: const SizedBox(
                                          width: 32,
                                          height: 32,
                                          child: Icon(
                                            Icons.add_rounded,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    )
                                    : QtyStepper(
                                      key: const ValueKey('stepper'),
                                      qty: n,
                                      compact: true,
                                      onAdd: () => s.add(item),
                                      onRemove: () => s.remove(item),
                                    ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
