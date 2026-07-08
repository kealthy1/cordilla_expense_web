import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'package:kordilla_expense_web/models/app_user.dart';
import 'package:kordilla_expense_web/widgets/app_shell.dart';
import 'package:kordilla_expense_web/widgets/kpi_card.dart';

class StationDashboardScreen extends StatelessWidget {
  final AppUser user;
  final String? selectedCategoryId;

  const StationDashboardScreen({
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

  DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  DateTime startOfWeek(DateTime date) {
    final today = dateOnly(date);
    return today.subtract(Duration(days: today.weekday - 1));
  }

  DateTime startOfMonth(DateTime date) {
    return DateTime(date.year, date.month, 1);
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

      if (trimmed.isEmpty) return '';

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
      'approvedAt',
      'userId',
      'uid',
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

    return parts.take(8).join(' • ');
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
    double minWidth = 520,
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
              dataRowMaxHeight: 74,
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

  Widget entryCountText(int count) {
    return Text(
      count.toString(),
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
          'Error loading data: $error',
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
    final yesterday = today.subtract(const Duration(days: 1));
    final weekStart = startOfWeek(today);
    final monthStart = startOfMonth(today);

    return PopScope(
      canPop: false,
      child: AppShell(
        user: user,
        title:
            selectedCategoryId == null ? 'Station Dashboard' : 'Category View',
        subtitle: selectedCategoryId == null
            ? 'Station ID: ${user.stationId ?? '-'} • All data entries'
            : 'Station ID: ${user.stationId ?? '-'} • Filtered by selected left-side tab',
        activeItem: selectedCategoryId ?? 'dashboard',
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: db
              .collection('expenses')
              .where('stationId', isEqualTo: user.stationId)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return loadingState();
            }

            if (snapshot.hasError) {
              return errorState(snapshot.error);
            }

            final allDocs = snapshot.data?.docs ?? [];

            final docs = allDocs.where((doc) {
              return matchesSelectedCategory(doc.data(), selectedCategoryId);
            }).toList();

            final todayDocs = docs.where((doc) {
              final expenseDate = getExpenseDate(doc.data());
              return expenseDate == today;
            }).toList();

            final yesterdayDocs = docs.where((doc) {
              final expenseDate = getExpenseDate(doc.data());
              return expenseDate == yesterday;
            }).toList();

            final weekDocs = docs.where((doc) {
              final expenseDate = getExpenseDate(doc.data());
              if (expenseDate == null) return false;

              return !expenseDate.isBefore(weekStart) &&
                  !expenseDate.isAfter(today);
            }).toList();

            final monthDocs = docs.where((doc) {
              final expenseDate = getExpenseDate(doc.data());
              if (expenseDate == null) return false;

              return !expenseDate.isBefore(monthStart) &&
                  !expenseDate.isAfter(today);
            }).toList();

            final categories = <String, int>{};

            for (final doc in docs) {
              final data = doc.data();
              final categoryName = getCategoryText(data);

              categories[categoryName] = (categories[categoryName] ?? 0) + 1;
            }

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
                            title: 'Today Entries',
                            value: todayDocs.length.toString(),
                            icon: Icons.today,
                          ),
                        ),
                        SizedBox(
                          width: 250,
                          child: KpiCard(
                            title: 'Yesterday Entries',
                            value: yesterdayDocs.length.toString(),
                            icon: Icons.history,
                          ),
                        ),
                        SizedBox(
                          width: 250,
                          child: KpiCard(
                            title: 'This Week Entries',
                            value: weekDocs.length.toString(),
                            icon: Icons.calendar_view_week,
                          ),
                        ),
                        SizedBox(
                          width: 250,
                          child: KpiCard(
                            title: 'This Month Entries',
                            value: monthDocs.length.toString(),
                            icon: Icons.calendar_month,
                          ),
                        ),
                        SizedBox(
                          width: 250,
                          child: KpiCard(
                            title: 'Total Entries',
                            value: docs.length.toString(),
                            icon: Icons.receipt_long,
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
                    sectionHeader(
                      context,
                      title: 'Category-wise Data Entries',
                      subtitle: 'Entries split by Firebase category',
                      icon: Icons.category,
                      color: cordrilaAmber,
                    ),
                    tableCard(
                      emptyMessage: 'No category data found.',
                      minWidth: 360,
                      columns: const [
                        DataColumn(label: Text('Category')),
                        DataColumn(label: Text('Entries')),
                      ],
                      rows: sortedCategories.map((entry) {
                        return DataRow(
                          cells: [
                            DataCell(Text(entry.key)),
                            DataCell(entryCountText(entry.value)),
                          ],
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 30),
                    sectionHeader(
                      context,
                      title: selectedCategoryId == null
                          ? 'Recent Data Entries'
                          : 'Selected Tab Data',
                      subtitle: selectedCategoryId == null
                          ? 'Latest entries submitted from your station'
                          : 'Latest entries for the selected category tab',
                      icon: Icons.history,
                      color: cordrilaRed,
                    ),
                    tableCard(
                      emptyMessage: 'No entries logged yet.',
                      minWidth: 860,
                      columns: const [
                        DataColumn(label: Text('Date')),
                        DataColumn(label: Text('Category')),
                        DataColumn(label: Text('Entered Data')),
                      ],
                      rows: recentDocs.map((doc) {
                        final data = doc.data();

                        return DataRow(
                          cells: [
                            DataCell(Text(getDateText(data))),
                            DataCell(Text(getCategoryText(data))),
                            DataCell(
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minWidth: 320,
                                  maxWidth: 580,
                                ),
                                child: Text(
                                  getEnteredDataText(data),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 2,
                                ),
                              ),
                            ),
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
