import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:foodcourt_bacalov/app/app.dart';
import 'package:foodcourt_bacalov/state/food_state.dart';
import 'package:foodcourt_bacalov/data/repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('FoodCourt demo sign-in opens the menu', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final state = FoodState(MockFoodRepository(), prefs);
    await state.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(value: state, child: const FoodCourtApp()),
    );
    await tester.pumpAndSettle();
    expect(find.text('FoodCourt'), findsOneWidget);
    await tester.tap(find.text('Войти'));
    await tester.pumpAndSettle();
    expect(find.text('Меню дня'), findsOneWidget);
  });
}
