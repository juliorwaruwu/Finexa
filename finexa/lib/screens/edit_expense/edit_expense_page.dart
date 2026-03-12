import 'package:finexa/models/expense_model.dart';
import 'package:finexa/providers/expense_provider.dart';
import 'package:finexa/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EditExpensePage extends StatefulWidget {
  final ExpenseModel expense;
  const EditExpensePage({super.key, required this.expense});

  @override
  State<EditExpensePage> createState() => _EditExpensePageState();
}

class _EditExpensePageState extends State<EditExpensePage> {
  late TextEditingController _name;
  late TextEditingController _amount;
  late TextEditingController _notes;
  String _category = 'General';
  DateTime _date = DateTime.now();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final e = widget.expense;
    _name = TextEditingController(text: e.name);
    _amount = TextEditingController(text: e.amount.toString());
    _category = e.category;
    _date = e.date;
    _notes = TextEditingController(); 
  }

  Future<void> _save() async {
    setState(() => _loading = true);
    final uid = AuthService.instance.currentUser!.uid;

    final updated = ExpenseModel(
      id: widget.expense.id,
      name: _name.text.trim(),
      amount: double.tryParse(_amount.text) ?? 0,
      category: _category,
      date: _date,
    );

    await Provider.of<ExpenseProvider>(context, listen: false)
        .updateExpense(uid, updated);

    setState(() => _loading = false);
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final uid = AuthService.instance.currentUser!.uid;
    await Provider.of<ExpenseProvider>(context, listen: false)
        .deleteExpense(uid, widget.expense.id);

    Navigator.pop(context);
  }

  Future<void> _pickDate() async {
    DateTime? d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _date = d);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f5f7),
      appBar: AppBar(
        backgroundColor: const Color(0xfff4f5f7),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Edit Expense",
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
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ---------- AMOUNT CARD ----------
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 26),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  "\$${_amount.text.isNotEmpty ? _amount.text : "0"}",
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ---------- DESCRIPTION ----------
            const Text(
              "Description",
              style: TextStyle(fontSize: 15, color: Colors.grey),
            ),
            const SizedBox(height: 6),

            _roundedInput(
              controller: _name,
              hint: "Lunch with colleagues",
            ),

            const SizedBox(height: 20),

            // ---------- CATEGORY ----------
            _label("Category"),
            _selectTile(
              icon: Icons.restaurant_menu,
              color: Colors.orange,
              text: _category,
              onTap: () {
                _showCategorySheet();
              },
            ),

            const SizedBox(height: 20),

            // ---------- DATE ----------
            _label("Date"),
            _selectTile(
              icon: Icons.calendar_month,
              color: Colors.green,
              text: _date.toString().split(" ")[0],
              onTap: _pickDate,
            ),

            const SizedBox(height: 20),

            // ---------- NOTES ----------
            _label("Notes"),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              height: 120,
              child: TextField(
                controller: _notes,
                maxLines: null,
                decoration: const InputDecoration(
                  hintText: "Optional details...",
                  border: InputBorder.none,
                ),
              ),
            ),

            const SizedBox(height: 35),

            // ---------- UPDATE BUTTON ----------
            GestureDetector(
              onTap: _loading ? null : _save,
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Center(
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Update Expense",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ---------- DELETE BUTTON ----------
            GestureDetector(
              onTap: _delete,
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.red),
                ),
                child: const Center(
                  child: Text(
                    "Delete Expense",
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ===== UI HELPERS =====

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(fontSize: 15, color: Colors.grey),
      ),
    );
  }

  Widget _roundedInput({required TextEditingController controller, required String hint}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      height: 55,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _selectTile({
    required IconData icon,
    required Color color,
    required String text,
    required Function() onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 55,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color.withOpacity(0.2),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Text(
              text,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const Spacer(),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  // Bottomsheet Category
  void _showCategorySheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        final categories = ["General", "Food", "Transport", "Shopping", "Others"];
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text("Select Category",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),
            for (var c in categories)
              ListTile(
                title: Text(c),
                onTap: () {
                  setState(() => _category = c);
                  Navigator.pop(context);
                },
              )
          ],
        );
      },
    );
  }
}
