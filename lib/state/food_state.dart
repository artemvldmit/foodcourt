import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:foodcourt_bacalov/data/models.dart';
import 'package:foodcourt_bacalov/data/repository.dart';

class FoodState extends ChangeNotifier {
  FoodState(this.repo, this.prefs);
  final FoodRepository repo;
  final SharedPreferences prefs;
  List<MenuItem> menuItems = [];
  List<FoodOrder> orderList = [];
  final Map<int, int> cart = {};
  String? token;
  String userName = 'Гость';
  bool loading = false;
  String? error;

  bool get usesServer => repo is HttpFoodRepository;

  Future<void> _cacheMenu() => prefs.setString(
    'foodcourt_menu',
    jsonEncode(menuItems.map((x) => x.toJson()).toList()),
  );
  Future<void> _cacheOrders() => prefs.setString(
    'foodcourt_orders',
    jsonEncode(orderList.map((x) => x.toJson()).toList()),
  );

  Future<void> load() async {
    try {
      menuItems = await repo.menu();
      await _cacheMenu();
    } catch (_) {
      final cached = prefs.getString('foodcourt_menu');
      menuItems =
          cached == null
              ? await MockFoodRepository().menu()
              : (jsonDecode(cached) as List)
                  .map((x) => MenuItem.fromJson(x))
                  .toList();
    }
    final saved = prefs.getString('foodcourt_cart');
    if (saved != null && saved.isNotEmpty) {
      for (final p in saved.split(',')) {
        final a = p.split(':');
        final id = int.tryParse(a.first), n = int.tryParse(a.last);
        if (a.length == 2 && id != null && n != null && n > 0) cart[id] = n;
      }
    }
    final cachedOrders = prefs.getString('foodcourt_orders');
    if (cachedOrders != null) {
      orderList =
          (jsonDecode(cachedOrders) as List)
              .map((x) => FoodOrder.fromJson(x))
              .toList();
    }
    final t = prefs.getString('foodcourt_token');
    if (t != null) {
      token = t;
      userName = prefs.getString('foodcourt_name') ?? 'Студент';
      if (repo is HttpFoodRepository) {
        (repo as HttpFoodRepository).useToken(t);
        try {
          menuItems = await repo.menu();
          orderList = await repo.orders(t);
          await _cacheMenu();
          await _cacheOrders();
        } catch (_) {}
      }
    }
    notifyListeners();
  }

  Future<void> login(
    String email,
    String password, {
    String? name,
    bool register = false,
  }) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      if (register) {
        await repo.register(name ?? '', email, password);
        userName = (name ?? '').trim().isEmpty ? 'Студент' : name!.trim();
        token =
            repo is HttpFoodRepository
                ? (repo as HttpFoodRepository).currentToken
                : await repo.login(email, password);
      } else {
        final prefix = email.trim().split('@').first;
        userName =
            prefix.isEmpty
                ? 'Студент'
                : prefix[0].toUpperCase() + prefix.substring(1);
        token = await repo.login(email, password);
      }
      token ??= 'demo-token';
      try {
        menuItems = await repo.menu();
        await _cacheMenu();
        if (repo is HttpFoodRepository) {
          orderList = await repo.orders(token!);
          await _cacheOrders();
        }
      } catch (_) {
        if (menuItems.isEmpty) menuItems = await MockFoodRepository().menu();
      }
      await prefs.setString('foodcourt_token', token!);
      await prefs.setString('foodcourt_name', userName);
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
      if (error!.contains('Failed to fetch') ||
          error!.contains('ClientException')) {
        error = 'Сервер недоступен. Проверьте, что backend запущен.';
      }
    }
    loading = false;
    notifyListeners();
  }

  void clearError() {
    if (error == null) return;
    error = null;
    notifyListeners();
  }

  Future<void> logout() async {
    token = null;
    userName = 'Гость';
    orderList = [];
    error = null;
    cart.clear();
    _saveCart();
    await prefs.remove('foodcourt_token');
    await prefs.remove('foodcourt_name');
    await prefs.remove('foodcourt_orders');
    notifyListeners();
  }

  Future<void> refresh() async {
    try {
      menuItems = await repo.menu();
      await _cacheMenu();
      if (token != null && repo is HttpFoodRepository) {
        orderList = await repo.orders(token!);
        await _cacheOrders();
      }
    } catch (_) {}
    notifyListeners();
  }

  MenuItem? itemById(int id) {
    for (final m in menuItems) {
      if (m.id == id) return m;
    }
    return null;
  }

  int qty(int id) => cart[id] ?? 0;
  int get cartCount => cart.values.fold(0, (s, x) => s + x);

  void add(MenuItem item, [int n = 1]) {
    cart[item.id] = (cart[item.id] ?? 0) + n;
    _saveCart();
    notifyListeners();
  }

  void remove(MenuItem item) {
    final n = (cart[item.id] ?? 0) - 1;
    if (n <= 0) {
      cart.remove(item.id);
    } else {
      cart[item.id] = n;
    }
    _saveCart();
    notifyListeners();
  }

  void removeAll(MenuItem item) {
    cart.remove(item.id);
    _saveCart();
    notifyListeners();
  }

  void clearCart() {
    cart.clear();
    _saveCart();
    notifyListeners();
  }

  void _saveCart() => prefs.setString(
    'foodcourt_cart',
    cart.entries.map((e) => '${e.key}:${e.value}').join(','),
  );

  List<OrderLine> get lines => [
    for (final e in cart.entries)
      if (itemById(e.key) case final m?)
        OrderLine(m.id, m.name, m.price, e.value),
  ];
  double get total => lines.fold(0, (s, x) => s + x.price * x.quantity);

  Future<void> checkout(String time, String comment) async {
    if (token == null) throw Exception('Сначала войдите в приложение');
    final o = await repo.createOrder(token!, lines, time, comment);
    orderList = [o, ...orderList];
    await _cacheOrders();
    cart.clear();
    _saveCart();
    notifyListeners();
  }
}
