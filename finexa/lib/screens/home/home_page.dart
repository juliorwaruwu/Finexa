import 'package:finexa/constants/colors.dart';
import 'package:finexa/models/expense_model.dart';
import 'package:finexa/providers/expense_provider.dart';
import 'package:finexa/providers/profile_provider.dart';
import 'package:finexa/screens/add_expense/add_expense_page.dart';
import 'package:finexa/screens/profile/profile_page.dart';
import 'package:finexa/screens/summary/summary_page.dart';
import 'package:finexa/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// --------------------------------------------------------
//                       HOME PAGE
// --------------------------------------------------------
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final user = AuthService.instance.currentUser!;
  int _index = 0;

  @override
  void initState() {
    super.initState();

    // Provider init
    Future.microtask(() {
      final expProv = Provider.of<ExpenseProvider>(context, listen: false);
      final profileProv = Provider.of<ProfileProvider>(context, listen: false);

      expProv.start(user.uid, context);   // ← FIXED
      profileProv.loadProfile(user.uid);  // load profile once
    });
  }

  // ICON KATEGORI
  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant;
      case 'transport':
        return Icons.directions_bus;
      case 'shopping':
        return Icons.shopping_bag;
      case 'bills':
        return Icons.receipt_long;
      case 'subscription':
        return Icons.subscriptions;
      default:
        return Icons.attach_money;
    }
  }

  // EXPENSE ITEM
  Widget _expenseItem(ExpenseModel e) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            spreadRadius: 1,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: Colors.grey.shade100,
            child: Icon(_categoryIcon(e.category), size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.name,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.label_rounded,
                        size: 14, color: Colors.black26),
                    const SizedBox(width: 4),
                    Text(e.category,
                        style: const TextStyle(
                            fontSize: 13, color: Colors.black45)),
                  ],
                )
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text("-Rp ${e.amount.toStringAsFixed(0)}",
                  style: const TextStyle(
                      color: Colors.red,
                      fontSize: 16,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text("${e.date.day}/${e.date.month}",
                  style: const TextStyle(color: Colors.black38, fontSize: 12))
            ],
          )
        ],
      ),
    );
  }

  // HOME UI
  Widget _homeUI(
      BuildContext context, ExpenseProvider prov, ProfileProvider profileProv) {
    final list = prov.expenses;
    final now = DateTime.now();
    final total = prov.totalForMonth(now.year, now.month);

    final budget = profileProv.profile?.monthlyBudget ?? 2000000;
    final progress = (total / budget).clamp(0, 1);

    return RefreshIndicator(
      onRefresh: () async {
        await profileProv.loadProfile(user.uid);
      },
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // WELCOME CARD
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _index = 2),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.primary.withOpacity(0.15),
                  child: const Icon(Icons.person, color: Colors.black),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Welcome",
                        style: TextStyle(fontSize: 13, color: Colors.black45)),
                    Text(
                      profileProv.profile?.name ?? "User",
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    )
                  ],
                )
              ],
            ),
          ),

          const SizedBox(height: 25),

          // SPENDING CARD
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withOpacity(0.95),
                  AppColors.primary.withOpacity(0.75),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                    color: AppColors.primary.withOpacity(0.25),
                    blurRadius: 20,
                    offset: const Offset(0, 8))
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Total Spending",
                    style: TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 6),
                Text("Rp ${total.toStringAsFixed(0)}",
                    style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Colors.white)),
                const SizedBox(height: 4),
                Text("from your Rp ${budget.toStringAsFixed(0)} monthly budget",
                    style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 14),
                Container(
                  height: 10,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: Colors.white.withOpacity(0.3)),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: progress.toDouble(),
                      backgroundColor: Colors.transparent,
                    ),
                  ),
                )
              ],
            ),
          ),

          const SizedBox(height: 30),

          const Text("Recent Expenses",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),

          for (var e in list) _expenseItem(e),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  // BODY
  Widget _body() {
    if (_index == 0) {
      return Consumer2<ExpenseProvider, ProfileProvider>(
        builder: (context, prov, profile, _) =>
            _homeUI(context, prov, profile),
      );
    } else if (_index == 1) {
      return const SummaryPage();
    } else {
      return const ProfilePage();
    }
  }

  // BUILD
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f6fa),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text("Expense Tracker",
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.black)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: () async {
              await AuthService.instance.signOut();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginPageWrapper()),
              );
            },
          )
        ],
      ),
      body: _body(),
      floatingActionButton: _index == 0
          ? FloatingActionButton(
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.add),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddExpensePage()),
              ),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey.shade400,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded, size: 28), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.pie_chart_rounded, size: 28), label: 'Summary'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded, size: 28), label: 'Profile'),
        ],
      ),
    );
  }
}

// --------------------------------------------------------
// wrapper login
// --------------------------------------------------------
class LoginPageWrapper extends StatelessWidget {
  const LoginPageWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text("Please reopen the app to login.")),
    );
  }
}
