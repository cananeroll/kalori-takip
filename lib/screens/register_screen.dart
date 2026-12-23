// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import '../app_core.dart';
import 'profile_setup_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _acceptedTerms = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final state = AppState.instance;
    final lang = state.language;
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final pass = _passwordController.text.trim();
    final confirm = _confirmController.text.trim();

    if (name.isEmpty) {
      _showMsg(lang == 'en' ? 'Please enter your full name.' : 'Lütfen ad soyad girin.');
      return;
    }
    if (email.isEmpty || !email.contains('@')) {
      _showMsg(lang == 'en' ? 'Please enter a valid email.' : 'Lütfen geçerli bir e-posta girin.');
      return;
    }
    if (pass.length < 6) {
      _showMsg(lang == 'en' ? 'Password must be at least 6 characters.' : 'Şifre en az 6 karakter olmalıdır.');
      return;
    }
    if (pass != confirm) {
      _showMsg(lang == 'en' ? 'Passwords do not match!' : 'Şifre ile şifre tekrarı aynı değil!');
      return;
    }
    if (!_acceptedTerms) {
      _showMsg(
        lang == 'en'
            ? 'You must accept the terms to register.'
            : 'Kayıt olmak için "Okudum, anladım" kutusunu işaretlemelisiniz.',
      );
      return;
    }

    final created = await state.register(name: name, email: email, password: pass);
    if (!mounted) return;

    if (!created) {
      _showMsg(
        lang == 'en'
            ? 'An account with this email already exists. Please log in.'
            : 'Bu e-posta hesabınızla zaten bir oturumunuz var, lütfen giriş yapın.',
      );
      Navigator.pop(context);
      return;
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const ProfileSetupScreen()),
      (route) => false,
    );
  }

  void _showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final lang = AppState.instance.language;
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.of(lang, 'register'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: AppStrings.of(lang, 'full_name'),
                prefixIcon: const Icon(Icons.person_outline),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: AppStrings.of(lang, 'email'),
                prefixIcon: const Icon(Icons.email_outlined),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: AppStrings.of(lang, 'password'),
                prefixIcon: const Icon(Icons.lock_outline),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _confirmController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: AppStrings.of(lang, 'confirm_password'),
                prefixIcon: const Icon(Icons.lock_reset_outlined),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _acceptedTerms,
              onChanged: (v) => setState(() => _acceptedTerms = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                AppStrings.of(lang, 'terms_accept'),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _acceptedTerms ? _handleRegister : null,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(AppStrings.of(lang, 'register')),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppStrings.of(lang, 'have_account')),
            ),
          ],
        ),
      ),
    );
  }
}