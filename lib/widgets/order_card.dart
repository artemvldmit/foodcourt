import 'package:flutter/material.dart';
import 'package:foodcourt_bacalov/data/models.dart';
import 'package:foodcourt_bacalov/theme/colors.dart';
import 'package:foodcourt_bacalov/utils/format.dart';
import 'package:foodcourt_bacalov/theme/theme.dart';
import 'package:foodcourt_bacalov/widgets/status_pill.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order});
  final FoodOrder order;
  @override
  Widget build(BuildContext context) {
    final o = order;
    final date = formatDate(o.createdAt);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: greenSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.receipt_long, color: green),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Заказ ${orderNumber(o.id)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: ink,
                      ),
                    ),
                    if (date.isNotEmpty)
                      Text(
                        date,
                        style: const TextStyle(color: muted, fontSize: 12.5),
                      ),
                  ],
                ),
              ),
              StatusPill(o.status),
            ],
          ),
          const Divider(height: 24),
          for (final l in o.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(l.name, style: const TextStyle(color: ink)),
                  ),
                  Text('× ${l.quantity}', style: const TextStyle(color: muted)),
                ],
              ),
            ),
          if (o.comment.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '💬 ${o.comment}',
                style: const TextStyle(
                  color: muted,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.schedule, size: 18, color: green),
              const SizedBox(width: 6),
              Text(
                'Выдача в ${o.pickupTime}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              Text(
                lei(o.total),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                  color: ink,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
