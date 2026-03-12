import 'package:finexa/models/expense_model.dart';
import 'package:finexa/screens/edit_expense/edit_expense_page.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ExpenseCard extends StatelessWidget {
  final ExpenseModel expense;
  final String uid;
  const ExpenseCard({super.key, required this.expense, required this.uid});

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('dd MMM yyyy');
    return Card(
      child: ListTile(
        title: Text(expense.name),
        subtitle: Text('${expense.category} • ${df.format(expense.date)}'),
        trailing: Text('Rp ${expense.amount.toStringAsFixed(0)}'),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditExpensePage(expense: expense))),
      ),
    );
  }
}
