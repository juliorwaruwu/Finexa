import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:finexa/models/expense_model.dart';

class ExpenseService {
  ExpenseService._private();
  static final ExpenseService instance = ExpenseService._private();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> expensesRef(String uid) {
    return _db.collection('expenses').doc(uid).collection('items');
  }

  Stream<List<ExpenseModel>> streamExpenses(String uid) {
    return expensesRef(uid)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => ExpenseModel.fromDoc(d)).toList());
  }

  Future<void> addExpense(String uid, ExpenseModel e) async {
    await expensesRef(uid).add(e.toMap());
  }

  Future<void> updateExpense(String uid, ExpenseModel e) async {
    await expensesRef(uid).doc(e.id).update(e.toMap());
  }

  Future<void> deleteExpense(String uid, String expenseId) async {
    await expensesRef(uid).doc(expenseId).delete();
  }

  Future<double> monthlyTotal(String uid, int year, int month) async {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 1);
    final snap = await expensesRef(uid)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThan: Timestamp.fromDate(end))
        .get();
    double sum = 0;
    for (var d in snap.docs) {
      sum += (d.data()['amount'] ?? 0).toDouble();
    }
    return sum;
  }
}
