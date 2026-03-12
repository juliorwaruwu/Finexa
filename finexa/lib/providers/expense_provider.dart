import 'dart:async';
import 'package:finexa/models/expense_model.dart';
import 'package:finexa/services/expense_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:finexa/providers/profile_provider.dart';

class ExpenseProvider extends ChangeNotifier {
  final List<ExpenseModel> _expenses = [];
  List<ExpenseModel> get expenses => List.unmodifiable(_expenses);

  StreamSubscription<List<ExpenseModel>>? _sub;

  // ========================= STREAM CONTROL =========================

  void start(String uid, BuildContext context) {
    _sub?.cancel();
    _sub = ExpenseService.instance.streamExpenses(uid).listen((items) {
      _expenses
        ..clear()
        ..addAll(items);

      notifyListeners();

      // AUTO SYNC SPENT THIS MONTH
      final now = DateTime.now();
      final total = totalForMonth(now.year, now.month);

      Provider.of<ProfileProvider>(context, listen: false)
          .updateSpentThisMonth(total);
    });
  }

  void stop() {
    _sub?.cancel();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  // ========================= CRUD =========================

  Future<void> addExpense(String uid, ExpenseModel e) async {
    await ExpenseService.instance.addExpense(uid, e);
  }

  Future<void> updateExpense(String uid, ExpenseModel e) async {
    await ExpenseService.instance.updateExpense(uid, e);
  }

  Future<void> deleteExpense(String uid, String id) async {
    await ExpenseService.instance.deleteExpense(uid, id);
  }

  // ========================= SUMMARY HELPERS =========================

  List<ExpenseModel> _filterByMonth(int year, int month) {
    return _expenses.where((e) =>
        e.date.year == year &&
        e.date.month == month).toList();
  }

  List<ExpenseModel> _filterByDay(int year, int month, int day) {
    return _expenses.where((e) =>
        e.date.year == year &&
        e.date.month == month &&
        e.date.day == day).toList();
  }

  // ========================= SUMMARY LOGIC =========================

  double totalForDay(int year, int month, int day) {
    return _filterByDay(year, month, day)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double totalForMonth(int year, int month) {
    return _filterByMonth(year, month)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double totalAllTime() {
    return _expenses.fold(0.0, (sum, e) => sum + e.amount);
  }

  Map<String, double> categoryTotals(int year, int month) {
    final map = <String, double>{};
    for (final e in _filterByMonth(year, month)) {
      final key = e.category.isNotEmpty ? e.category : "Other";
      map[key] = (map[key] ?? 0) + e.amount;
    }
    return map;
  }

  Map<String, dynamic> topCategory(int year, int month) {
    final totals = categoryTotals(year, month);
    if (totals.isEmpty) {
      return {"category": "-", "amount": 0.0};
    }
    final entry = totals.entries.reduce((a, b) => a.value > b.value ? a : b);
    return {"category": entry.key, "amount": entry.value};
  }

  Map<String, dynamic> busiestDay(int year, int month) {
    final map = <DateTime, double>{};
    for (final e in _filterByMonth(year, month)) {
      final key = DateTime(e.date.year, e.date.month, e.date.day);
      map[key] = (map[key] ?? 0) + e.amount;
    }
    if (map.isEmpty) {
      return {"date": null, "amount": 0.0};
    }
    final entry = map.entries.reduce((a, b) => a.value > b.value ? a : b);
    return {"date": entry.key, "amount": entry.value};
  }

  double totalForWeek(DateTime date) {
    final weekStart = date.subtract(Duration(days: date.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 6));

    return _expenses.where((e) {
      final d = DateTime(e.date.year, e.date.month, e.date.day);
      return d.isAtSameMomentAs(weekStart) ||
          (d.isAfter(weekStart) && d.isBefore(weekEnd.add(const Duration(days: 1))));
    }).fold(0.0, (sum, e) => sum + e.amount);
  }
}
