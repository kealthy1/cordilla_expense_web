import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:kordilla_expense_web/core/date_rules.dart';
import 'package:kordilla_expense_web/models/app_user.dart';
import 'package:kordilla_expense_web/models/expense_category.dart';
import 'package:kordilla_expense_web/models/station.dart';
import 'package:kordilla_expense_web/services/auth_service.dart';
import 'package:kordilla_expense_web/services/firestore_service.dart';
import 'package:kordilla_expense_web/widgets/app_shell.dart';

class AddExpenseScreen extends StatefulWidget {
  final AppUser user;
  final String? initialCategoryId;

  const AddExpenseScreen({
    super.key,
    required this.user,
    this.initialCategoryId,
  });

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final FirestoreService firestoreService = FirestoreService();

  DateTime expenseDate = DateRules.dateOnly(DateTime.now());

  String? selectedStationId;
  String? selectedCategoryId;
  String? error;

  final Map<String, TextEditingController> controllers = {};

  static const Color cordrilaPurple = Color(0xFF6F2DA8);
  static const Color cordrilaAmber = Color(0xFFF8B735);
  static const Color cordrilaTeal = Color(0xFF08AEB0);
  static const Color cordrilaRed = Color(0xFFC93409);
  static const Color cordrilaBlack = Color(0xFF231F20);
  static const Color cardBorder = Color(0xFFE8E2DA);

  @override
  void initState() {
    super.initState();

    selectedCategoryId = widget.initialCategoryId;

    if (!widget.user.isAdmin) {
      selectedStationId = widget.user.stationId;
    }
  }

  Future<void> logout() async {
    await AuthService().signOut();

    if (mounted) {
      context.go('/login');
    }
  }

  Future<void> pickDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: expenseDate,
      firstDate: DateRules.dateOnly(now).subtract(const Duration(days: 1)),
      lastDate: DateRules.dateOnly(now),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: cordrilaPurple,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: cordrilaBlack,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null) return;

    if (!widget.user.isAdmin && !DateRules.canStationUserAdd(picked)) {
      setState(() {
        error = 'Only today and yesterday expenses are allowed.';
      });
      return;
    }

    setState(() {
      expenseDate = picked;
      error = null;
    });
  }

  TextEditingController getController(String key) {
    controllers.putIfAbsent(key, () => TextEditingController());
    return controllers[key]!;
  }

  StationModel? getSelectedStation(List<StationModel> stations) {
    if (selectedStationId == null) return null;

    try {
      return stations.firstWhere(
        (station) => station.id == selectedStationId,
      );
    } catch (_) {
      return null;
    }
  }

  ExpenseCategoryModel? getSelectedCategory(
    List<ExpenseCategoryModel> categories,
  ) {
    if (selectedCategoryId == null) return null;

    try {
      return categories.firstWhere(
        (category) => category.id == selectedCategoryId,
      );
    } catch (_) {
      return null;
    }
  }

  InputDecoration fieldDecoration({
    required String label,
    IconData? icon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: icon == null ? null : Icon(icon),
      filled: true,
      fillColor: const Color(0xFFFAFAF8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: cardBorder),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.black.withOpacity(0.08)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: cordrilaPurple,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: cordrilaRed.withOpacity(0.65),
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: cordrilaRed,
          width: 1.5,
        ),
      ),
    );
  }

  IconData getFieldIcon(ExpenseFieldModel field) {
    final key = field.key.toLowerCase();
    final label = field.label.toLowerCase();

    if (field.type == 'number') return Icons.currency_rupee;
    if (field.type == 'dropdown') return Icons.arrow_drop_down_circle_outlined;

    if (key.contains('description') || label.contains('description')) {
      return Icons.notes;
    }

    if (key.contains('remark') || label.contains('remark')) {
      return Icons.comment_outlined;
    }

    if (key.contains('voucher') || label.contains('voucher')) {
      return Icons.confirmation_number_outlined;
    }

    if (key.contains('paid') || label.contains('paid')) {
      return Icons.person_outline;
    }

    if (key.contains('mode') || label.contains('mode')) {
      return Icons.payments_outlined;
    }

    if (key.contains('vehicle') || label.contains('vehicle')) {
      return Icons.local_shipping_outlined;
    }

    if (key.contains('fuel') || label.contains('fuel')) {
      return Icons.local_gas_station_outlined;
    }

    if (key.contains('staff') || label.contains('staff')) {
      return Icons.groups_outlined;
    }

    return Icons.edit_note;
  }

  Widget buildDynamicField(ExpenseFieldModel field) {
    final controller = getController(field.key);

    if (field.type == 'dropdown') {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: DropdownButtonFormField<String>(
          value: controller.text.isEmpty ? null : controller.text,
          decoration: fieldDecoration(
            label: field.label,
            icon: getFieldIcon(field),
          ),
          dropdownColor: Colors.white,
          items: field.options.map((option) {
            return DropdownMenuItem<String>(
              value: option,
              child: Text(option),
            );
          }).toList(),
          onChanged: (value) {
            controller.text = value ?? '';
          },
          validator: (value) {
            if (field.required && (value == null || value.trim().isEmpty)) {
              return '${field.label} is required';
            }

            return null;
          },
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: field.type == 'number'
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        maxLines: field.key == 'remarks' || field.key == 'description' ? 3 : 1,
        decoration: fieldDecoration(
          label: field.label,
          icon: getFieldIcon(field),
        ),
        validator: (value) {
          if (field.required && (value == null || value.trim().isEmpty)) {
            return '${field.label} is required';
          }

          if (field.type == 'number' &&
              value != null &&
              value.trim().isNotEmpty) {
            final parsed = num.tryParse(value.trim());

            if (parsed == null) {
              return 'Enter valid number';
            }
          }

          return null;
        },
      ),
    );
  }

  Future<void> submitExpense({
    required List<ExpenseCategoryModel> categories,
    required List<StationModel> stations,
  }) async {
    final selectedStation = getSelectedStation(stations);
    final selectedCategory = getSelectedCategory(categories);

    if (selectedStation == null) {
      setState(() {
        error = 'Station not found. Please check user station mapping.';
      });
      return;
    }

    if (selectedCategory == null) {
      setState(() {
        error = 'Please select expense type.';
      });
      return;
    }

    if (!widget.user.isAdmin && !DateRules.canStationUserAdd(expenseDate)) {
      setState(() {
        error = 'Only today and yesterday expenses are allowed.';
      });
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final Map<String, dynamic> data = {};

    for (final field in selectedCategory.fields) {
      final value = controllers[field.key]?.text.trim() ?? '';

      if (field.type == 'number') {
        data[field.key] = value.isEmpty ? null : num.tryParse(value);
      } else {
        data[field.key] = value;
      }
    }

    try {
      await firestoreService.addExpense(
        user: widget.user,
        stationId: selectedStation.id,
        stationName: selectedStation.stationName,
        category: selectedCategory,
        expenseDate: expenseDate,
        data: data,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: cordrilaTeal,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 10),
              Text(
                'Expense saved successfully.',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      );

      for (final controller in controllers.values) {
        controller.clear();
      }

      setState(() {
        selectedStationId = widget.user.isAdmin ? null : widget.user.stationId;
        selectedCategoryId = widget.initialCategoryId;
        error = null;
        expenseDate = DateRules.dateOnly(DateTime.now());
      });

      if (!widget.user.isAdmin) {
        context.go('/station/dashboard');
      }
    } catch (e) {
      setState(() {
        error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void handleStreamError() {
    Future.microtask(() async {
      await AuthService().signOut();

      if (mounted) {
        context.go('/login');
      }
    });
  }

  @override
  void dispose() {
    for (final controller in controllers.values) {
      controller.dispose();
    }

    super.dispose();
  }

  Widget errorCard(String message) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cordrilaRed.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: cordrilaRed.withOpacity(0.22),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline,
            color: cordrilaRed,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: cordrilaRed,
                fontWeight: FontWeight.w800,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget loadingState(String message) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(26),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: cardBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: cordrilaPurple),
            const SizedBox(height: 16),
            Text(
              message,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: cordrilaBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget emptyState({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(30),
        constraints: const BoxConstraints(maxWidth: 520),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: cardBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.035),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: cordrilaAmber.withOpacity(0.16),
              child: Icon(icon, color: cordrilaAmber, size: 32),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: cordrilaBlack,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black54,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget stationReadOnlyCard(List<StationModel> stations) {
    final station = getSelectedStation(stations);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: cordrilaTeal.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: cordrilaTeal.withOpacity(0.22),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: cordrilaTeal.withOpacity(0.14),
            child: const Icon(
              Icons.location_city,
              color: cordrilaTeal,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              station == null
                  ? 'Station: ${widget.user.stationId ?? '-'}'
                  : '${station.stationCode} - ${station.stationName}',
              style: const TextStyle(
                color: cordrilaBlack,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget compactDateCard() {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: pickDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFFAFAF8),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: cardBorder),
        ),
        child: Row(
          children: [
            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: cordrilaPurple.withOpacity(0.10),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.calendar_today,
                color: cordrilaPurple,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Expense Date',
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    DateRules.yyyyMmDd(expenseDate),
                    style: const TextStyle(
                      color: cordrilaBlack,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.edit_calendar,
              color: cordrilaPurple,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  Widget formCard({
    required List<StationModel> stations,
    required List<ExpenseCategoryModel> categories,
  }) {
    final selectedCategory = getSelectedCategory(categories);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: cardBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 22,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      height: 44,
                      width: 44,
                      decoration: BoxDecoration(
                        color: cordrilaPurple.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.receipt_long,
                        color: cordrilaPurple,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Add Expense',
                            style: TextStyle(
                              color: cordrilaBlack,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Station: ${widget.user.stationId ?? '-'}',
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                compactDateCard(),
                const SizedBox(height: 18),
                if (error != null) ...[
                  errorCard(error!),
                  const SizedBox(height: 18),
                ],
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 720;

                    final categoryField = DropdownButtonFormField<String>(
                      value: selectedCategoryId,
                      decoration: fieldDecoration(
                        label: 'Expense Type',
                        icon: Icons.category,
                      ),
                      dropdownColor: Colors.white,
                      items: categories.map((category) {
                        return DropdownMenuItem<String>(
                          value: category.id,
                          child: Text(category.categoryName),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedCategoryId = value;
                          error = null;

                          for (final controller in controllers.values) {
                            controller.clear();
                          }
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select expense type';
                        }

                        return null;
                      },
                    );

                    if (!isWide) {
                      return Column(
                        children: [
                          stationReadOnlyCard(stations),
                          const SizedBox(height: 16),
                          categoryField,
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: stationReadOnlyCard(stations),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: categoryField,
                        ),
                      ],
                    );
                  },
                ),
                if (selectedCategory != null) ...[
                  const SizedBox(height: 18),
                  ...selectedCategory.fields.map(buildDynamicField),
                ],
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: cordrilaPurple,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(17),
                      ),
                    ),
                    onPressed: () {
                      submitExpense(
                        categories: categories,
                        stations: stations,
                      );
                    },
                    icon: const Icon(Icons.save),
                    label: const Text(
                      'Save Expense',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AppShell(
        user: widget.user,
        title: 'Add Expense',
        subtitle: 'Station entry • Firebase category-based dynamic form',
        activeItem: selectedCategoryId ?? 'add-expense',
        child: StreamBuilder<List<StationModel>>(
          stream: firestoreService.stations(),
          builder: (context, stationSnapshot) {
            if (stationSnapshot.connectionState == ConnectionState.waiting) {
              return loadingState('Loading stations...');
            }

            if (stationSnapshot.hasError) {
              handleStreamError();

              return loadingState('Connection issue. Logging out...');
            }

            final stations = stationSnapshot.data ?? [];

            if (stations.isEmpty) {
              return emptyState(
                icon: Icons.location_off,
                title: 'No active stations found',
                message: 'Please add active stations in Firebase first.',
              );
            }

            return StreamBuilder<List<ExpenseCategoryModel>>(
              stream: firestoreService.categories(),
              builder: (context, categorySnapshot) {
                if (categorySnapshot.connectionState ==
                    ConnectionState.waiting) {
                  return loadingState('Loading expense categories...');
                }

                if (categorySnapshot.hasError) {
                  handleStreamError();

                  return loadingState('Connection issue. Logging out...');
                }

                final categories = categorySnapshot.data ?? [];

                if (categories.isEmpty) {
                  return emptyState(
                    icon: Icons.category_outlined,
                    title: 'No expense categories found',
                    message:
                        'Please add active expense categories in Firebase first.',
                  );
                }

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: ListView(
                      padding: const EdgeInsets.all(24),
                      children: [
                        formCard(
                          stations: stations,
                          categories: categories,
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _DecorCircle extends StatelessWidget {
  final double size;
  final Color color;

  const _DecorCircle({
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}
