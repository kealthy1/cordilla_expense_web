import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';

class AuthGuard extends StatelessWidget {
  final Widget Function(AppUser user) builder;

  const AuthGuard({
    super.key,
    required this.builder,
  });

  Future<AppUser?> _loadUser(BuildContext context) async {
    try {
      return await AuthService().getCurrentAppUser();
    } catch (_) {
      await AuthService().signOut();

      if (context.mounted) {
        context.go('/login');
      }

      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppUser?>(
      future: _loadUser(context),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final user = snapshot.data;

        if (user == null) {
          return const Scaffold(
            body: Center(
              child: Text('Redirecting to login...'),
            ),
          );
        }

        return builder(user);
      },
    );
  }
}
