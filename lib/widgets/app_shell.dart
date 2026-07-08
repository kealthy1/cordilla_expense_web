import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:kordilla_expense_web/models/app_user.dart';
import 'package:kordilla_expense_web/models/expense_category.dart';
import 'package:kordilla_expense_web/services/auth_service.dart';
import 'package:kordilla_expense_web/services/firestore_service.dart';

class AppShell extends StatelessWidget {
  final AppUser user;
  final String title;
  final String subtitle;
  final String activeItem;
  final Widget child;

  const AppShell({
    super.key,
    required this.user,
    required this.title,
    required this.subtitle,
    required this.activeItem,
    required this.child,
  });

  static const Color cordrilaPurple = Color(0xFF6F2DA8);
  static const Color cordrilaAmber = Color(0xFFF8B735);
  static const Color cordrilaTeal = Color(0xFF08AEB0);
  static const Color cordrilaRed = Color(0xFFC93409);
  static const Color cordrilaBlack = Color(0xFF231F20);
  static const Color sidebarBg = Color(0xFF07182E);
  static const Color pageBg = Color(0xFFF8F7F4);
  static const Color cardBorder = Color(0xFFE8E2DA);

  Future<void> logout(BuildContext context) async {
    await AuthService().signOut();

    if (context.mounted) {
      context.go('/login');
    }
  }

  Color categoryColor(int index) {
    final colors = [
      cordrilaRed,
      cordrilaPurple,
      cordrilaTeal,
      cordrilaAmber,
    ];

    return colors[index % colors.length];
  }

  IconData categoryIcon(String name) {
    final lower = name.toLowerCase();

    if (lower.contains('petty') || lower.contains('cash')) {
      return Icons.account_balance_wallet;
    }

    if (lower.contains('vehicle') || lower.contains('fuel')) {
      return Icons.local_shipping;
    }

    if (lower.contains('utr') || lower.contains('staff')) {
      return Icons.groups;
    }

    if (lower.contains('salary')) {
      return Icons.payments;
    }

    if (lower.contains('vendor')) {
      return Icons.store;
    }

    if (lower.contains('delivery') || lower.contains('associate')) {
      return Icons.two_wheeler;
    }

    return Icons.receipt_long;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      body: StreamBuilder<List<ExpenseCategoryModel>>(
        stream: FirestoreService().categories(),
        builder: (context, snapshot) {
          final categories = snapshot.data ?? [];

          return Row(
            children: [
              _Sidebar(
                user: user,
                activeItem: activeItem,
                categories: categories,
                categoryColor: categoryColor,
                categoryIcon: categoryIcon,
                onLogout: () => logout(context),
              ),
              Expanded(
                child: Column(
                  children: [
                    _TopBar(
                      title: title,
                      subtitle: subtitle,
                      user: user,
                      onLogout: () => logout(context),
                    ),
                    Expanded(
                      child: child,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  final AppUser user;
  final String activeItem;
  final List<ExpenseCategoryModel> categories;
  final Color Function(int index) categoryColor;
  final IconData Function(String name) categoryIcon;
  final VoidCallback onLogout;

  const _Sidebar({
    required this.user,
    required this.activeItem,
    required this.categories,
    required this.categoryColor,
    required this.categoryIcon,
    required this.onLogout,
  });

  static const Color cordrilaPurple = Color(0xFF6F2DA8);
  static const Color cordrilaAmber = Color(0xFFF8B735);
  static const Color cordrilaTeal = Color(0xFF08AEB0);
  static const Color cordrilaRed = Color(0xFFC93409);
  static const Color sidebarBg = Color(0xFF07182E);

  @override
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      color: sidebarBg,
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  children: [
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Row(
                        children: [
                          Container(
                            height: 48,
                            width: 48,
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Image.asset(
                              'assets/images/cordrila_logo.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'CORDRILA',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 18,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Infrastructure Pvt. Ltd.',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    _MenuItem(
                      icon: Icons.dashboard,
                      title: 'Dashboard',
                      active: activeItem == 'dashboard',
                      color: cordrilaRed,
                      onTap: () {
                        if (user.isAdmin) {
                          context.go('/admin');
                        } else {
                          context.go('/station/dashboard');
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    if (user.isAdmin)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(22, 18, 22, 8),
                        child: Row(
                          children: [
                            Text(
                              'EXPENSE CATEGORIES',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.45),
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (categories.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 10,
                        ),
                        child: Text(
                          'No categories found',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.45),
                            fontSize: 12,
                          ),
                        ),
                      )
                    else if (user.isAdmin)
                      ...categories.asMap().entries.map((entry) {
                        final index = entry.key;
                        final category = entry.value;

                        return _MenuItem(
                          icon: categoryIcon(category.categoryName),
                          title: category.categoryName,
                          active: activeItem == category.id,
                          color: categoryColor(index),
                          onTap: () {
                            if (user.isAdmin) {
                              context.go('/admin?categoryId=${category.id}');
                            } else {
                              context.go(
                                '/station/dashboard?categoryId=${category.id}',
                              );
                            }
                          },
                        );
                      }),
                    if (!user.isAdmin) ...[
                      const SizedBox(height: 18),
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.12),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Quick Actions',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...categories.asMap().entries.map((entry) {
                              final index = entry.key;
                              final category = entry.value;
                              final color = categoryColor(index);

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 9),
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: color,
                                    side: BorderSide(
                                      color: color.withOpacity(0.55),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: () {
                                    context.go(
                                      '/station/add-expense?categoryId=${category.id}',
                                    );
                                  },
                                  icon: const Icon(Icons.add, size: 17),
                                  label: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      'Add ${category.categoryName}',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 18),
              decoration: BoxDecoration(
                color: sidebarBg,
                border: Border(
                  top: BorderSide(
                    color: Colors.white.withOpacity(0.08),
                  ),
                ),
              ),
              child: _MenuItem(
                icon: Icons.logout,
                title: 'Logout',
                active: false,
                color: cordrilaRed,
                onTap: onLogout,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.active,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: active ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: active
                ? null
                : Border.all(
                    color: Colors.white.withOpacity(0.04),
                  ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: active ? Colors.white : Colors.white70,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: active ? Colors.white : Colors.white70,
                    fontWeight: active ? FontWeight.w900 : FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final String title;
  final String subtitle;
  final AppUser user;
  final VoidCallback onLogout;

  const _TopBar({
    required this.title,
    required this.subtitle,
    required this.user,
    required this.onLogout,
  });

  static const Color cordrilaPurple = Color(0xFF6F2DA8);
  static const Color cordrilaBlack = Color(0xFF231F20);
  static const Color cardBorder = Color(0xFFE8E2DA);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: cardBorder),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.menu,
            color: cordrilaBlack,
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: cordrilaBlack,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          CircleAvatar(
            backgroundColor: cordrilaPurple.withOpacity(0.10),
            child: const Icon(
              Icons.person,
              color: cordrilaPurple,
            ),
          ),
          const SizedBox(width: 10),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.name.isEmpty ? 'User' : user.name,
                style: const TextStyle(
                  color: cordrilaBlack,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
              ),
              Text(
                user.isAdmin ? 'Admin' : 'Station User',
                style: const TextStyle(
                  color: Colors.black54,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          IconButton.filledTonal(
            tooltip: 'Logout',
            style: IconButton.styleFrom(
              foregroundColor: cordrilaPurple,
              backgroundColor: cordrilaPurple.withOpacity(0.08),
            ),
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
    );
  }
}
