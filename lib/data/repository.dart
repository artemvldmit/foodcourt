import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models.dart';

abstract interface class FoodRepository {
  Future<List<MenuItem>> menu({
    String search = '',
    String category = 'Все',
    int page = 1,
  });
  Future<List<FoodOrder>> orders(String token);
  Future<FoodOrder> createOrder(
    String token,
    List<OrderLine> items,
    String pickupTime,
    String comment,
  );
  Future<String> login(String email, String password);
  Future<void> register(String name, String email, String password);
}

class MockFoodRepository implements FoodRepository {
  final List<FoodOrder> _orders = [];
  final _menu = <MenuItem>[
    const MenuItem(
      id: 1,
      name: 'Плацинда с брынзой',
      description: 'Тёплая домашняя плацинда с местной брынзой и зеленью.',
      price: 38,
      category: 'Основное',
      imageUrl: '🥧',
    ),
    const MenuItem(
      id: 2,
      name: 'Курица с булгуром',
      description: 'Запечённая курица, булгур и сезонные овощи.',
      price: 72,
      category: 'Основное',
      imageUrl: '🍗',
    ),
    const MenuItem(
      id: 3,
      name: 'Овощной суп',
      description: 'Лёгкий суп из сезонных овощей.',
      price: 32,
      category: 'Основное',
      imageUrl: '🍲',
    ),
    const MenuItem(
      id: 4,
      name: 'Картофель по-домашнему',
      description: 'Запечённый картофель с розмарином.',
      price: 24,
      category: 'Гарнир',
      imageUrl: '🥔',
    ),
    const MenuItem(
      id: 5,
      name: 'Салат из свёклы',
      description: 'Свёкла, орехи и лёгкая заправка.',
      price: 26,
      category: 'Гарнир',
      imageUrl: '🥗',
    ),
    const MenuItem(
      id: 6,
      name: 'Сырники',
      description: 'Творожные сырники со сметаной.',
      price: 35,
      category: 'Десерт',
      imageUrl: '🥞',
    ),
    const MenuItem(
      id: 7,
      name: 'Компот из яблок',
      description: 'Домашний компот без искусственных добавок.',
      price: 15,
      category: 'Напитки',
      imageUrl: '🧃',
    ),
    const MenuItem(
      id: 8,
      name: 'Кофе латте',
      description: 'Эспрессо и нежное молоко.',
      price: 28,
      category: 'Напитки',
      imageUrl: '☕',
    ),
  ];
  @override
  Future<List<MenuItem>> menu({
    String search = '',
    String category = 'Все',
    int page = 1,
  }) async =>
      _menu
          .where(
            (x) =>
                (category == 'Все' || x.category == category) &&
                (search.isEmpty ||
                    x.name.toLowerCase().contains(search.toLowerCase())),
          )
          .toList();
  @override
  Future<List<FoodOrder>> orders(String token) async =>
      List.unmodifiable(_orders.reversed);
  @override
  Future<FoodOrder> createOrder(
    String token,
    List<OrderLine> items,
    String pickupTime,
    String comment,
  ) async {
    final o = FoodOrder(
      id: DateTime.now().millisecondsSinceEpoch,
      items: List.of(items),
      total: items.fold(0, (s, x) => s + x.price * x.quantity),
      status: 'Принят',
      pickupTime: pickupTime,
      comment: comment,
      createdAt: DateTime.now().toIso8601String(),
    );
    _orders.add(o);
    return o;
  }

  @override
  Future<String> login(String email, String password) async {
    if (email.trim().isEmpty || password.isEmpty)
      throw Exception('Введите email и пароль');
    return 'demo-token';
  }

  @override
  Future<void> register(String name, String email, String password) async {
    if (name.trim().isEmpty || !email.contains('@') || password.length < 6)
      throw Exception('Проверьте имя, email и пароль (не менее 6 символов)');
  }
}

class HttpFoodRepository implements FoodRepository {
  HttpFoodRepository(this.baseUrl);
  final String baseUrl;
  String? _token;
  String? get currentToken => _token;
  void useToken(String token) => _token = token;
  Uri _uri(String path, [Map<String, String>? q]) =>
      Uri.parse('$baseUrl$path').replace(queryParameters: q);
  Map<String, String> _headers([String? token]) => {
    'Content-Type': 'application/json',
    if ((token ?? _token) != null) 'Authorization': 'Bearer ${token ?? _token}',
  };
  dynamic _decode(http.Response r) {
    final body = r.body.isEmpty ? {} : jsonDecode(r.body);
    if (r.statusCode < 200 || r.statusCode >= 300)
      throw Exception(
        body is Map
            ? (body['error']?['message'] ?? 'Ошибка сервера')
            : 'Ошибка сервера',
      );
    return body;
  }

  @override
  Future<String> login(String email, String password) async {
    final r = await http.post(
      _uri('/auth/login'),
      headers: _headers(),
      body: jsonEncode({'email': email, 'password': password}),
    );
    final j = _decode(r);
    _token = j['token'] as String;
    return _token!;
  }

  @override
  Future<void> register(String name, String email, String password) async {
    final r = await http.post(
      _uri('/auth/register'),
      headers: _headers(),
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
    final j = _decode(r);
    _token = j['token'] as String;
  }

  @override
  Future<List<MenuItem>> menu({
    String search = '',
    String category = 'Все',
    int page = 1,
  }) async {
    final j = _decode(
      await http.get(
        _uri('/menu-items', {
          'search': search,
          'category': category == 'Все' ? '' : category,
          'page': '$page',
          'limit': '20',
        }),
        headers: _headers(),
      ),
    );
    return (j['items'] as List).map((x) => MenuItem.fromJson(x)).toList();
  }

  @override
  Future<List<FoodOrder>> orders(String token) async {
    final j = _decode(
      await http.get(_uri('/orders'), headers: _headers(token)),
    );
    return (j['items'] as List).map((x) => FoodOrder.fromJson(x)).toList();
  }

  @override
  Future<FoodOrder> createOrder(
    String token,
    List<OrderLine> items,
    String pickupTime,
    String comment,
  ) async {
    final r = await http.post(
      _uri('/orders'),
      headers: _headers(token),
      body: jsonEncode({
        'items': items.map((x) => x.toJson()).toList(),
        'pickupTime': pickupTime,
        'comment': comment,
      }),
    );
    return FoodOrder.fromJson(_decode(r));
  }
}
