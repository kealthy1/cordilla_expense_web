import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kordilla_expense_web/widgets/auth_guard.dart';

import 'core/app_theme.dart';
import 'firebase_options.dart';
import 'screens/auth/login_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/station/station_dashboard_screen.dart';
import 'screens/station/add_expense_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const KordillaApp());
}

class KordillaApp extends StatelessWidget {
  const KordillaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/',
          redirect: (context, state) => '/login',
        ),
        GoRoute(
          path: '/admin',
          builder: (context, state) {
            final categoryId = state.uri.queryParameters['categoryId'];

            return AuthGuard(
              builder: (user) {
                if (!user.isAdmin) {
                  return const Scaffold(
                    body: Center(
                      child: Text('Access denied. Admin only.'),
                    ),
                  );
                }

                return AdminDashboardScreen(
                  user: user,
                  selectedCategoryId: categoryId,
                );
              },
            );
          },
        ),
        GoRoute(
          path: '/station/dashboard',
          builder: (context, state) {
            final categoryId = state.uri.queryParameters['categoryId'];

            return AuthGuard(
              builder: (user) => StationDashboardScreen(
                user: user,
                selectedCategoryId: categoryId,
              ),
            );
          },
        ),
        GoRoute(
          path: '/station/add-expense',
          builder: (context, state) {
            final categoryId = state.uri.queryParameters['categoryId'];

            return AuthGuard(
              builder: (user) => AddExpenseScreen(
                user: user,
                initialCategoryId: categoryId,
              ),
            );
          },
        ),
        GoRoute(
          path: '/station/add-expense',
          builder: (context, state) {
            return AuthGuard(
              builder: (user) => AddExpenseScreen(user: user),
            );
          },
        ),
      ],
    );

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'CORDRILA EXPENSE TRACKER',
      theme: AppTheme.light(),
      routerConfig: router,
    );
  }
}
