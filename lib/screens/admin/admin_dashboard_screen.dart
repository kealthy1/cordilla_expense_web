import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:kordilla_expense_web/models/app_user.dart';
import 'package:kordilla_expense_web/widgets/app_shell.dart';
import 'package:kordilla_expense_web/widgets/kpi_card.dart';

class AdminDashboardScreen extends StatelessWidget {
  final AppUser user;
  final String? selectedCategoryId;

  const AdminDashboardScreen({
    super.key,
    required this.user,
    this.selectedCategoryId,
  });

  static const Color cordrilaPurple = Color(0xFF6F2DA8);
  static const Color cordrilaAmber = Color(0xFFF8B735);
  static const Color cordrilaTeal = Color(0xFF08AEB0);
  static const Color cordrilaRed = Color(0xFFC93409);
  static const Color cordrilaBlack = Color(0xFF231F20);
  static const Color cardBorder = Color(0xFFE8E2DA);

  num readNumber(dynamic value) {
    if (value is num) return value;

    if (value is String) {
      final cleaned = value.replaceAll('₹', '').replaceAll(',', '').trim();
      return num.tryParse(cleaned) ?? 0;
    }

    return 0;
  }

  num getAmount(Map<String, dynamic> expense) {
    num total = 0;

    total += readNumber(expense['amount']);
    total += readNumber(expense['cash']);
    total += readNumber(expense['fuelCost']);
    total += readNumber(expense['maintenance']);
    total += readNumber(expense['tollParking']);
    total += readNumber(expense['driverCost']);

    final dynamicData = expense['data'];

    if (dynamicData is Map) {
      final data = Map<String, dynamic>.from(dynamicData);

      total += readNumber(data['amount']);
      total += readNumber(data['cash']);
      total += readNumber(data['fuelCost']);
      total += readNumber(data['maintenance']);
      total += readNumber(data['tollParking']);
      total += readNumber(data['driverCost']);
    }

    return total;
  }

  DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  DateTime? getExpenseDate(Map<String, dynamic> data) {
    final value = data['expenseDate'];

    if (value is Timestamp) {
      return dateOnly(value.toDate());
    }

    if (value is String) {
      try {
        return dateOnly(DateTime.parse(value));
      } catch (_) {
        return null;
      }
    }

    final dateKey = data['expenseDateKey'];

    if (dateKey is String) {
      try {
        return dateOnly(DateTime.parse(dateKey));
      } catch (_) {
        return null;
      }
    }

    return null;
  }

  String getDateText(Map<String, dynamic> data) {
    final dateKey = data['expenseDateKey'];

    if (dateKey is String && dateKey.isNotEmpty) {
      return dateKey;
    }

    final value = data['expenseDate'];

    if (value is String) {
      return value;
    }

    if (value is Timestamp) {
      final date = value.toDate();
      final year = date.year.toString().padLeft(4, '0');
      final month = date.month.toString().padLeft(2, '0');
      final day = date.day.toString().padLeft(2, '0');

      return '$year-$month-$day';
    }

    return '-';
  }

  Map<String, dynamic> getFormData(Map<String, dynamic> data) {
    final dynamicData = data['data'];

    if (dynamicData is Map) {
      return Map<String, dynamic>.from(dynamicData);
    }

    return {};
  }

  bool matchesSelectedCategory(
    Map<String, dynamic> data,
    String? selectedCategoryId,
  ) {
    if (selectedCategoryId == null) return true;

    final formData = getFormData(data);

    final categoryId = data['categoryId']?.toString();
    final categoryName = data['categoryName']?.toString();
    final category = data['category']?.toString();
    final formCategory = formData['category']?.toString();

    return categoryId == selectedCategoryId ||
        categoryName == selectedCategoryId ||
        category == selectedCategoryId ||
        formCategory == selectedCategoryId;
  }

  String getCategoryText(Map<String, dynamic> data) {
    final formData = getFormData(data);

    final categoryName = data['categoryName'] ??
        data['category'] ??
        formData['category'] ??
        'Unknown';

    return categoryName.toString();
  }

  String getStationText(Map<String, dynamic> data) {
    final station = data['stationName'] ?? data['stationId'] ?? '-';
    return station.toString();
  }

  String cleanLabel(String key) {
    final spaced =
        key.replaceAll('_', ' ').replaceAll('-', ' ').replaceAllMapped(
              RegExp(r'([a-z])([A-Z])'),
              (match) => '${match.group(1)} ${match.group(2)}',
            );

    return spaced
        .split(' ')
        .where((word) => word.trim().isNotEmpty)
        .map((word) {
      final trimmed = word.trim();
      return trimmed[0].toUpperCase() + trimmed.substring(1);
    }).join(' ');
  }

  bool shouldHideField(String key) {
    final hiddenKeys = {
      'category',
      'categoryId',
      'categoryName',
      'stationId',
      'stationName',
      'stationCode',
      'expenseDate',
      'expenseDateKey',
      'createdAt',
      'updatedAt',
      'createdBy',
      'createdByName',
      'approvedBy',
    };

    return hiddenKeys.contains(key);
  }

  String formatValue(dynamic value) {
    if (value == null) return '';

    if (value is Timestamp) {
      return getDateText({'expenseDate': value});
    }

    if (value is num) {
      return value.toString();
    }

    return value.toString();
  }

  String getEnteredDataText(Map<String, dynamic> data) {
    final formData = getFormData(data);

    final combined = <String, dynamic>{};

    combined.addAll(data);
    combined.addAll(formData);

    final parts = <String>[];

    combined.forEach((key, value) {
      if (shouldHideField(key)) return;

      final formattedValue = formatValue(value).trim();

      if (formattedValue.isEmpty) return;
      if (formattedValue == 'null') return;

      parts.add('${cleanLabel(key)}: $formattedValue');
    });

    if (parts.isEmpty) {
      final description = data['description'] ?? formData['description'];
      if (description != null && description.toString().trim().isNotEmpty) {
        return description.toString();
      }

      return '-';
    }

    return parts.take(6).join(' • ');
  }

  Widget sectionHeader(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    String? subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: color,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: cordrilaBlack,
                      ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.black54,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget emptyCard(String message) {
    return Align(
      alignment: Alignment.center,
      child: Container(
        constraints: const BoxConstraints(minWidth: 320),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: cardBorder),
        ),
        child: Center(
          child: Text(
            message,
            style: const TextStyle(
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget tableCard({
    required List<DataColumn> columns,
    required List<DataRow> rows,
    required String emptyMessage,
    double minWidth = 420,
  }) {
    if (rows.isEmpty) {
      return emptyCard(emptyMessage);
    }

    return Align(
      alignment: Alignment.center,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Container(
          constraints: BoxConstraints(
            minWidth: minWidth,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: cardBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.035),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Theme(
            data: ThemeData(
              dividerColor: const Color(0xFFEFE8DD),
              dataTableTheme: DataTableThemeData(
                headingTextStyle: const TextStyle(
                  color: cordrilaBlack,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
                dataTextStyle: const TextStyle(
                  color: cordrilaBlack,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                headingRowColor: WidgetStateProperty.all(
                  cordrilaPurple.withOpacity(0.08),
                ),
              ),
            ),
            child: DataTable(
              headingRowHeight: 54,
              dataRowMinHeight: 50,
              dataRowMaxHeight: 68,
              horizontalMargin: 22,
              columnSpacing: 26,
              columns: columns,
              rows: rows,
            ),
          ),
        ),
      ),
    );
  }

  Widget amountText(num amount) {
    return Text(
      '₹ ${amount.toStringAsFixed(2)}',
      style: const TextStyle(
        fontWeight: FontWeight.w900,
        color: cordrilaPurple,
      ),
    );
  }

  Widget loadingState() {
    return const Center(
      child: CircularProgressIndicator(
        color: cordrilaPurple,
      ),
    );
  }

  Widget errorState(Object? error) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: cordrilaRed.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: cordrilaRed.withOpacity(0.22),
          ),
        ),
        child: Text(
          'Error loading expenses: $error',
          style: const TextStyle(
            color: cordrilaRed,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;
    final today = dateOnly(DateTime.now());

    return PopScope(
      canPop: false,
      child: AppShell(
        user: user,
        title: selectedCategoryId == null ? 'Dashboard' : 'Category View',
        subtitle: selectedCategoryId == null
            ? 'Admin view • All stations and all Firebase categories'
            : 'Admin view • Filtered by selected Firebase category',
        activeItem: selectedCategoryId ?? 'dashboard',
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: db.collection('expenses').snapshots(),
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return loadingState();
            }

            if (snap.hasError) {
              return errorState(snap.error);
            }

            final allDocs = snap.data?.docs ?? [];

            final docs = selectedCategoryId == null
                ? allDocs
                : allDocs.where((doc) {
                    final data = doc.data();
                    return data['categoryId'] == selectedCategoryId;
                  }).toList();

            num total = 0;
            num todayTotal = 0;

            final stations = <String, num>{};
            final categories = <String, num>{};

            for (final doc in docs) {
              final data = doc.data();
              final amount = getAmount(data);
              final expenseDate = getExpenseDate(data);

              total += amount;

              if (expenseDate == today) {
                todayTotal += amount;
              }

              final stationName =
                  data['stationName']?.toString().trim().isNotEmpty == true
                      ? data['stationName'].toString()
                      : 'Unknown';

              final categoryName =
                  data['categoryName']?.toString().trim().isNotEmpty == true
                      ? data['categoryName'].toString()
                      : data['category']?.toString().trim().isNotEmpty == true
                          ? data['category'].toString()
                          : 'Unknown';

              stations[stationName] = (stations[stationName] ?? 0) + amount;
              categories[categoryName] =
                  (categories[categoryName] ?? 0) + amount;
            }

            final sortedStations = stations.entries.toList()
              ..sort((a, b) => b.value.compareTo(a.value));

            final sortedCategories = categories.entries.toList()
              ..sort((a, b) => b.value.compareTo(a.value));

            final recentDocs = docs.toList()
              ..sort((a, b) {
                final aDate = getExpenseDate(a.data()) ?? DateTime(1900);
                final bDate = getExpenseDate(b.data()) ?? DateTime(1900);
                return bDate.compareTo(aDate);
              });

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1320),
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        SizedBox(
                          width: 250,
                          child: KpiCard(
                            title: 'Overall Expense',
                            value: '₹ ${total.toStringAsFixed(2)}',
                            icon: Icons.payments,
                          ),
                        ),
                        SizedBox(
                          width: 250,
                          child: KpiCard(
                            title: 'Today Expense',
                            value: '₹ ${todayTotal.toStringAsFixed(2)}',
                            icon: Icons.today,
                          ),
                        ),
                        SizedBox(
                          width: 250,
                          child: KpiCard(
                            title: 'Entries',
                            value: docs.length.toString(),
                            icon: Icons.receipt_long,
                          ),
                        ),
                        SizedBox(
                          width: 250,
                          child: KpiCard(
                            title: 'Stations',
                            value: stations.length.toString(),
                            icon: Icons.location_city,
                          ),
                        ),
                        SizedBox(
                          width: 250,
                          child: KpiCard(
                            title: 'Categories',
                            value: categories.length.toString(),
                            icon: Icons.category,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 900;

                        final stationSection = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            sectionHeader(
                              context,
                              title: 'Station-wise Expense',
                              subtitle: 'Total spending grouped by station',
                              icon: Icons.location_city,
                              color: cordrilaTeal,
                            ),
                            tableCard(
                              emptyMessage: 'No station expense data found.',
                              minWidth: 360,
                              columns: const [
                                DataColumn(label: Text('Station')),
                                DataColumn(label: Text('Amount')),
                              ],
                              rows: sortedStations.map((entry) {
                                return DataRow(
                                  cells: [
                                    DataCell(Text(entry.key)),
                                    DataCell(amountText(entry.value)),
                                  ],
                                );
                              }).toList(),
                            ),
                          ],
                        );

                        final categorySection = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            sectionHeader(
                              context,
                              title: 'Category-wise Expense',
                              subtitle: 'Expense split by Firebase category',
                              icon: Icons.category,
                              color: cordrilaAmber,
                            ),
                            tableCard(
                              emptyMessage: 'No category expense data found.',
                              minWidth: 360,
                              columns: const [
                                DataColumn(label: Text('Category')),
                                DataColumn(label: Text('Amount')),
                              ],
                              rows: sortedCategories.map((entry) {
                                return DataRow(
                                  cells: [
                                    DataCell(Text(entry.key)),
                                    DataCell(amountText(entry.value)),
                                  ],
                                );
                              }).toList(),
                            ),
                          ],
                        );

                        if (!isWide) {
                          return Column(
                            children: [
                              stationSection,
                              const SizedBox(height: 28),
                              categorySection,
                            ],
                          );
                        }

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: stationSection),
                            const SizedBox(width: 24),
                            Expanded(child: categorySection),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 30),
                    sectionHeader(
                      context,
                      title: 'Recent Expenses',
                      subtitle: selectedCategoryId == null
                          ? 'Latest entries received from all stations'
                          : 'Latest entries for selected category',
                      icon: Icons.history,
                      color: cordrilaRed,
                    ),
                    tableCard(
                      emptyMessage: 'No expense entries found.',
                      minWidth: 820,
                      columns: const [
                        DataColumn(label: Text('Date')),
                        DataColumn(label: Text('Station')),
                        DataColumn(label: Text('Category')),
                        DataColumn(label: Text('Description')),
                        DataColumn(label: Text('Amount')),
                      ],
                      rows: recentDocs.map((doc) {
                        final data = doc.data();
                        final dynamicData = data['data'];

                        Map<String, dynamic> formData = {};

                        if (dynamicData is Map) {
                          formData = Map<String, dynamic>.from(dynamicData);
                        }

                        final description = data['description'] ??
                            formData['description'] ??
                            '-';

                        final station =
                            data['stationName'] ?? data['stationId'] ?? '-';

                        final category = data['categoryName'] ??
                            data['category'] ??
                            formData['category'] ??
                            '-';

                        final date = getDateText(data);
                        final amount = getAmount(data);

                        return DataRow(
                          cells: [
                            DataCell(Text(date.toString())),
                            DataCell(Text(station.toString())),
                            DataCell(Text(category.toString())),
                            DataCell(
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minWidth: 160,
                                  maxWidth: 280,
                                ),
                                child: Text(
                                  description.toString(),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            DataCell(amountText(amount)),
                          ],
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
