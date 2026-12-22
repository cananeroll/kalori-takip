// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import '../app_core.dart';
import 'login_screen.dart';
import 'main_shell.dart';
import 'profile_setup_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final state = AppState.instance;
    if (!state.isLoaded) {
      await state.load();
    }
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;

    final Widget target;
    if (!state.isLoggedIn) {
      target = const LoginScreen();
    } else if (!state.profileCompleted) {
      target = const ProfileSetupScreen();
    } else {
      target = const MainShell();
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => target),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = AppState.instance.language;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.restaurant_menu_rounded,
                size: 72,
                color: cs.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              AppStrings.of(lang, 'app_name'),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              lang == 'en'
                  ? 'Smart AI Nutrition Assistant'
                  : 'Yapay Zeka Destekli Beslenme Asistanı',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 28),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
