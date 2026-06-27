import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/date_rules.dart';
import '../models/app_user.dart';
import '../models/expense_category.dart';
import '../models/station.dart';

class FirestoreService {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  Stream<List<Station>> stations() => db.collection('stations').where('isActive', isEqualTo: true).snapshots().map(
        (s) => s.docs.map((d) => Station.fromMap(d.id, d.data())).toList(),
      );

  Stream<List<ExpenseCategory>> categories() => db.collection('expense_categories').where('isActive', isEqualTo: true).snapshots().map(
        (s) => s.docs.map((d) => ExpenseCategory.fromMap(d.id, d.data())).toList(),
      );

  Future<void> addExpense({
    required AppUser user,
    required String stationId,
    required String stationName,
    required ExpenseCategory category,
    required DateTime expenseDate,
    required Map<String, dynamic> data,
  }) async {
    if (!user.isAdmin && user.stationId != stationId) {
      throw Exception('Station users can add only their own station expense.');
    }
    if (!user.isAdmin && !DateRules.canStationUserAdd(expenseDate)) {
      throw Exception('Only today and yesterday expenses are allowed.');
    }

    final amount = _extractAmount(category.id, data);
    await db.collection('expenses').add({
      'stationId': stationId,
      'stationName': stationName,
      'categoryId': category.id,
      'categoryName': category.name,
      'expenseDate': Timestamp.fromDate(DateRules.dateOnly(expenseDate)),
      'expenseDateKey': DateRules.yyyyMmDd(expenseDate),
      'amount': amount,
      'data': data,
      'createdBy': user.uid,
      'createdByName': user.name,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  num _extractAmount(String categoryId, Map<String, dynamic> data) {
    final keys = ['amount', 'fuelCost', 'maintenance', 'tollParking', 'driverCost'];
    num total = 0;
    for (final k in keys) {
      final v = data[k];
      if (v is num) total += v;
      if (v is String) total += num.tryParse(v) ?? 0;
    }
    return total;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> expenseStream({String? stationId, DateTime? from, DateTime? to}) {
    Query<Map<String, dynamic>> q = db.collection('expenses');
    if (stationId != null && stationId.isNotEmpty) q = q.where('stationId', isEqualTo: stationId);
    if (from != null) q = q.where('expenseDate', isGreaterThanOrEqualTo: Timestamp.fromDate(DateRules.dateOnly(from)));
    if (to != null) q = q.where('expenseDate', isLessThan: Timestamp.fromDate(DateRules.dateOnly(to).add(const Duration(days: 1))));
    return q.orderBy('expenseDate', descending: true).snapshots();
  }

  Future<void> requestCategory({required AppUser user, required String categoryName, required String reason}) async {
    final ref = await db.collection('category_requests').add({
      'categoryName': categoryName,
      'reason': reason,
      'requestedBy': user.uid,
      'requestedByName': user.name,
      'stationId': user.stationId,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
    await db.collection('notifications').add({
      'title': 'New category request',
      'message': '${user.name} requested category: $categoryName',
      'type': 'category_request',
      'sourceId': ref.id,
      'status': 'unread',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> requestStation({required AppUser user, required String stationCode, required String stationName}) async {
    final ref = await db.collection('station_requests').add({
      'stationCode': stationCode,
      'stationName': stationName,
      'requestedBy': user.uid,
      'requestedByName': user.name,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
    await db.collection('notifications').add({
      'title': 'New station request',
      'message': '${user.name} requested station: $stationName',
      'type': 'station_request',
      'sourceId': ref.id,
      'status': 'unread',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
