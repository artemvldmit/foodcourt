import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:foodcourt_bacalov/state/food_state.dart';
import 'package:foodcourt_bacalov/theme/theme.dart';
import 'package:foodcourt_bacalov/app/router.dart';
import 'package:foodcourt_bacalov/app/device_frame.dart';

class FoodCourtApp extends StatefulWidget {
  const FoodCourtApp({super.key});
  @override
  State<FoodCourtApp> createState() => _FoodCourtAppState();
}

class _FoodCourtAppState extends State<FoodCourtApp> {
  late final GoRouter router = buildRouter(
    context.read<FoodState>().token != null,
  );
  @override
  void dispose() {
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'FoodCourt',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    routerConfig: router,
    builder: (c, child) => DeviceFrame(child: child!),
  );
}
