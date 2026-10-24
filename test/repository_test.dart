import 'package:flutter_test/flutter_test.dart';
import 'package:foodcourt_bacalov/data/models.dart';
import 'package:foodcourt_bacalov/data/repository.dart';

void main() {
  test('menu filter returns only the selected category', () async {
    final repo = MockFoodRepository();
    final rows = await repo.menu(category: 'Напитки');
    expect(rows, isNotEmpty);
    expect(rows.every((x) => x.category == 'Напитки'), isTrue);
  });
  test('order total uses price and quantity', () async {
    final repo = MockFoodRepository();
    final order = await repo.createOrder(
      'demo',
      [const OrderLine(1, 'Блюдо', 38, 2)],
      '12:00',
      '',
    );
    expect(order.total, 76);
    expect(order.status, 'Принят');
  });
}
