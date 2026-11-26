
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import '../main_screen.dart';
import '../auth/login_screen.dart';
import '../customer/customer_application_screen.dart';

import '../../providers/transaction_provider.dart';
import '../../services/firebase/customer_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _startApp();
  }

  Future<void> _startApp() async {
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;

    // Step 1: Check login
    if (user == null) {
      _navigate(const LoginScreen());
      return;
    }

    // Step 2: Check customer application
    try {
      final hasApplication =
          await CustomerService().hasApplication();

      if (!mounted) return;

      if (!hasApplication) {
        _navigate(const CustomerApplicationScreen());
        return;
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to check application: $e'),
        ),
      );
      return;
    }

    // Step 3: Load transactions belonging to the logged-in user
    try {
      await context
          .read<TransactionProvider>()
          .loadForCurrentUser();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to load transactions: $e'),
        ),
      );
      return;
    }

    if (!mounted) return;

    // Step 4: Open the main application
    _navigate(const MainScreen());
  }

  void _navigate(Widget screen) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.account_balance_wallet_rounded,
              size: 90,
              color: Colors.blue,
            ),
            const SizedBox(height: 20),
            const Text(
              'SpendWise',
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Track Every Rupee Wisely',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
