class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.imageUrl,
    this.isAvailable = true,
  });
  final int id;
  final String name, description, category, imageUrl;
  final double price;
  final bool isAvailable;
  factory MenuItem.fromJson(Map<String, dynamic> j) => MenuItem(
    id: (j['id'] as num).toInt(),
    name: j['name'] as String,
    description: j['description'] as String? ?? '',
    price: (j['price'] as num).toDouble(),
    category: j['category'] as String,
    imageUrl: j['imageUrl'] as String? ?? '',
    isAvailable:
        j['isAvailable'] is bool
            ? j['isAvailable'] as bool
            : (j['isAvailable'] as num?)?.toInt() != 0,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'price': price,
    'category': category,
    'imageUrl': imageUrl,
    'isAvailable': isAvailable,
  };
}

class OrderLine {
  const OrderLine(this.itemId, this.name, this.price, this.quantity);
  final int itemId, quantity;
  final String name;
  final double price;
  Map<String, dynamic> toJson() => {
    'itemId': itemId,
    'name': name,
    'price': price,
    'quantity': quantity,
  };
}

class FoodOrder {
  const FoodOrder({
    required this.id,
    required this.items,
    required this.total,
    required this.status,
    required this.pickupTime,
    required this.comment,
    required this.createdAt,
  });
  final int id;
  final List<OrderLine> items;
  final double total;
  final String status, pickupTime, comment, createdAt;
  factory FoodOrder.fromJson(Map<String, dynamic> j) => FoodOrder(
    id: j['id'] as int,
    items:
        (j['items'] as List)
            .map(
              (x) => OrderLine(
                (x['itemId'] as num).toInt(),
                x['name'] as String,
                (x['price'] as num).toDouble(),
                (x['quantity'] as num).toInt(),
              ),
            )
            .toList(),
    total: (j['total'] as num).toDouble(),
    status: j['status'] as String,
    pickupTime: j['pickupTime'] as String,
    comment: j['comment'] as String? ?? '',
    createdAt: j['createdAt'] as String? ?? '',
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'items': items.map((x) => x.toJson()).toList(),
    'total': total,
    'status': status,
    'pickupTime': pickupTime,
    'comment': comment,
    'createdAt': createdAt,
  };
}
