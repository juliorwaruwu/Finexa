import 'package:finexa/models/expense_model.dart';
import 'package:finexa/providers/expense_provider.dart';
import 'package:finexa/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class AddExpensePage extends StatefulWidget {
  const AddExpensePage({super.key});

  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  final _name = TextEditingController();
  final _amount = TextEditingController();
  String _category = 'General';
  DateTime _selectedDate = DateTime.now();
  bool _loading = false;

  Future<void> _save() async {
    if (_name.text.isEmpty || _amount.text.isEmpty) return;

    setState(() => _loading = true);
    final uid = AuthService.instance.currentUser!.uid;

    final expense = ExpenseModel(
      id: const Uuid().v4(),
      name: _name.text.trim(),
      amount: double.tryParse(_amount.text) ?? 0,
      category: _category,
      date: _selectedDate,
    );

    await Provider.of<ExpenseProvider>(context, listen: false)
        .addExpense(uid, expense);

    setState(() => _loading = false);
    Navigator.pop(context);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) setState(() => _selectedDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          "Add Expense",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [

            const SizedBox(height: 8),

            // AMOUNT LABEL
            const Text(
              "Amount",
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 4),

            // AMOUNT VALUE BIG
            Text(
              "Rp ${_amount.text.isEmpty ? '0' : _amount.text}",
              style: const TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            // ===== INPUT NAMA =====
            _label("Expense Name"),
            _inputField(
              controller: _name,
              hint: "Lunch with client",
              icon: Icons.edit_note_rounded,
            ),

            const SizedBox(height: 20),

            // ===== INPUT CATEGORY =====
            _label("Category"),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: _boxDecoration(),
              child: DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(border: InputBorder.none),
                items: const [
                  DropdownMenuItem(value: 'General', child: Text('General')),
                  DropdownMenuItem(value: 'Food', child: Text('Food')),
                  DropdownMenuItem(value: 'Transport', child: Text('Transport')),
                  DropdownMenuItem(value: 'Shopping', child: Text('Shopping')),
                  DropdownMenuItem(value: 'Others', child: Text('Others')),
                ],
                onChanged: (v) => setState(() => _category = v!),
              ),
            ),

            const SizedBox(height: 20),

            // ===== DATE =====
            _label("Date"),
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                decoration: _boxDecoration(),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month_outlined, color: Colors.grey),
                    const SizedBox(width: 10),
                    Text(
                      "${_selectedDate.toLocal()}".split(" ")[0],
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ===== AMOUNT INPUT =====
            _label("Amount (Input)"),
            _inputField(
              controller: _amount,
              hint: "0",
              icon: Icons.attach_money_rounded,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
            ),

            const SizedBox(height: 40),

            // ===== SAVE BUTTON =====
            GestureDetector(
              onTap: _loading ? null : _save,
              child: Container(
                height: 55,
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Save Expense",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ---------- WIDGET HELPERS ----------

  Widget _label(String text) => Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
      );

  BoxDecoration _boxDecoration() => BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(14),
      );

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    IconData? icon,
    TextInputType? keyboardType,
    Function(String)? onChanged,
  }) {
    return Container(
      decoration: _boxDecoration(),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          prefixIcon: icon != null
              ? Icon(icon, color: Colors.grey)
              : null,
          hintText: hint,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }
}
