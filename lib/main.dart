import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:foodcourt_bacalov/data/repository.dart';
import 'package:foodcourt_bacalov/state/food_state.dart';
import 'package:foodcourt_bacalov/app/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final api = const String.fromEnvironment('API_BASE_URL');
  final repo = api.isEmpty ? MockFoodRepository() : HttpFoodRepository(api);
  final app = FoodState(repo, prefs);
  await app.load();
  runApp(ChangeNotifierProvider.value(value: app, child: const FoodCourtApp()));
}
