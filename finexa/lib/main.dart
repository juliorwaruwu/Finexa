import 'package:finexa/constants/colors.dart';
import 'package:finexa/providers/expense_provider.dart';
import 'package:finexa/providers/profile_provider.dart';
import 'package:finexa/screens/auth/login_page.dart';
import 'package:finexa/screens/home/home_page.dart';
import 'package:finexa/services/auth_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ⬇️ Init Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const ExpenseApp());
}

class ExpenseApp extends StatelessWidget {
  const ExpenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ExpenseProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()), // ⬅️ ini digabungkan
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Expense Tracker',
        theme: ThemeData(
          primaryColor: AppColors.primary,
          useMaterial3: true,
        ),
        home: const RootDecider(),
      ),
    );
  }
}

class RootDecider extends StatefulWidget {
  const RootDecider({super.key});

  @override
  State<RootDecider> createState() => _RootDeciderState();
}

class _RootDeciderState extends State<RootDecider> {
  bool _initializing = true;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    await AuthService.instance.init();
    setState(() => _initializing = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_initializing) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return StreamBuilder(
      stream: AuthService.instance.userChanges,
      builder: (context, snapshot) {
        final user = snapshot.data;
        if (user == null) return const LoginPage();
        return const HomePage();
      },
    );
  }
}
