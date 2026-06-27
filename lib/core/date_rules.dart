class DateRules {
  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static bool canStationUserAdd(DateTime expenseDate, {DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    final selected = dateOnly(expenseDate);
    return selected == today || selected == yesterday;
  }

  static String yyyyMmDd(DateTime d) {
    final x = dateOnly(d);
    return '${x.year.toString().padLeft(4, '0')}-${x.month.toString().padLeft(2, '0')}-${x.day.toString().padLeft(2, '0')}';
  }
}
