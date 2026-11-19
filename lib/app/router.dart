import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:foodcourt_bacalov/app/app_shell.dart';
import 'package:foodcourt_bacalov/screens/login_page.dart';
import 'package:foodcourt_bacalov/screens/menu_page.dart';
import 'package:foodcourt_bacalov/screens/dish_page.dart';
import 'package:foodcourt_bacalov/screens/cart_page.dart';
import 'package:foodcourt_bacalov/screens/checkout_page.dart';
import 'package:foodcourt_bacalov/screens/orders_page.dart';
import 'package:foodcourt_bacalov/screens/profile_page.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

CustomTransitionPage<void> fadePage(LocalKey key, Widget child) =>
    CustomTransitionPage(
      key: key,
      child: child,
      transitionDuration: const Duration(milliseconds: 420),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (c, a, _, child) {
        final curved = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween(begin: 0.97, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );

CustomTransitionPage<void> detailPage(GoRouterState s, Widget child) =>
    CustomTransitionPage(
      key: s.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 400),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (c, a, _, child) {
        final curved = CurvedAnimation(
          parent: a,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.06),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );

GoRouter buildRouter(bool signedIn) => GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: signedIn ? '/menu' : '/login',
  routes: [
    GoRoute(
      path: '/login',
      pageBuilder:
          (c, s) => fadePage(const ValueKey('login'), const LoginPage()),
    ),
    StatefulShellRoute(
      pageBuilder:
          (c, s, shell) =>
              fadePage(const ValueKey('shell'), AppShell(shell: shell)),
      navigatorContainerBuilder:
          (c, shell, children) => FadeThroughBranches(
            index: shell.currentIndex,
            children: children,
          ),
      branches: [
        StatefulShellBranch(
          routes: [GoRoute(path: '/menu', builder: (c, s) => const MenuPage())],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/cart', builder: (c, s) => const CartPage())],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/orders', builder: (c, s) => const OrdersPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/profile', builder: (c, s) => const ProfilePage()),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/dish/:id',
      pageBuilder:
          (c, s) => detailPage(
            s,
            DishPage(id: int.tryParse(s.pathParameters['id'] ?? '') ?? -1),
          ),
    ),
    GoRoute(
      path: '/checkout',
      pageBuilder: (c, s) => detailPage(s, const CheckoutPage()),
    ),
  ],
);
