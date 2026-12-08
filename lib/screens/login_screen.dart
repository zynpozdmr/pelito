import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/peli_mascot.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final StorageService _storageService = StorageService();

  final _usernameController = TextEditingController();
  final _surnameController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _surnameController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final username = _usernameController.text.trim();
    final surname = _surnameController.text.trim();

    if (username.isEmpty || surname.isEmpty) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in your username and surname.')),
      );
      return;
    }

    await _storageService.saveUsername(username);
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                  child: Column(
                    children: [
                      const PeliMascot(size: 130, hopHeight: 5),
                      const SizedBox(height: 28),
                      const Text('Welcome Back', style: AppTextStyles.displayLarge),
                      const SizedBox(height: 8),
                      const Text('Please login to your account', style: AppTextStyles.caption),
                      const SizedBox(height: 32),
                      TextField(
                        controller: _usernameController,
                        textInputAction: TextInputAction.next,
                        decoration: _fieldDecoration('Username', Icons.person_outline),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _surnameController,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _login(),
                        decoration: _fieldDecoration('Surname', Icons.badge_outlined),
                      ),
                      const SizedBox(height: 28),
                      ElevatedButton(onPressed: _login, child: const Text('Login')),
                    ],
                  ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Text('2026', style: AppTextStyles.caption),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint, IconData icon) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.outline),
    );
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 16),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }
}
