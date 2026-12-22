// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import '../app_core.dart';
import 'fridge_recipe_screen.dart';
import 'goal_screen.dart';
import 'login_screen.dart';
import 'notifications_screen.dart';
import 'profile_setup_screen.dart';
import 'recommendations_screen.dart';

class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final s = AppState.instance;
        final lang = s.language;
        final cs = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(title: Text(AppStrings.of(lang, 'settings'))),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: cs.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: cs.primary,
                        foregroundColor: cs.onPrimary,
                        child: Text(
                          (s.userName.isNotEmpty ? s.userName[0] : 'U').toUpperCase(),
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.userName.isEmpty ? s.userEmail : s.userName,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            Text(s.userEmail, style: Theme.of(context).textTheme.bodySmall),
                            const SizedBox(height: 4),
                            Text(
                              '${s.heightCm.toStringAsFixed(0)} cm • ${s.weightKg.toStringAsFixed(1)} kg • VKİ ${s.bmi.toStringAsFixed(1)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person_outline),
                      title: Text(AppStrings.of(lang, 'edit_profile')),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ProfileSetupScreen(isEditing: true),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.flag_outlined),
                      title: Text(AppStrings.of(lang, 'change_goal')),
                      subtitle: Text(
                        '${s.targetWeightKg.toStringAsFixed(1)} kg • ${s.dailyCalorieGoal} kcal/${lang == 'en' ? 'day' : 'gün'}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const GoalScreen(isEditing: true)),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.notifications_outlined),
                      title: Text(AppStrings.of(lang, 'notifications')),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.lightbulb_outline),
                      title: Text(AppStrings.of(lang, 'recommendations')),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RecommendationsScreen()),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.kitchen_outlined),
                      title: Text(AppStrings.of(lang, 'fridge_recipe')),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const FridgeRecipeScreen()),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: Icon(s.isDarkMode ? Icons.dark_mode : Icons.light_mode),
                      title: Text(AppStrings.of(lang, 'theme')),
                      subtitle: Text(
                        s.isDarkMode
                            ? AppStrings.of(lang, 'dark')
                            : AppStrings.of(lang, 'light'),
                      ),
                      value: s.isDarkMode,
                      onChanged: (v) => s.setDarkMode(v),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.language),
                      title: Text(AppStrings.of(lang, 'language')),
                      trailing: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'tr', label: Text('TR')),
                          ButtonSegment(value: 'en', label: Text('EN')),
                        ],
                        selected: {s.language},
                        onSelectionChanged: (set) => s.setLanguage(set.first),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (s.favoriteRecipes.isNotEmpty) ...[
                Text(
                  AppStrings.of(lang, 'favorites'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                ...s.favoriteRecipes.map(
                  (r) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.favorite, color: Colors.redAccent),
                      title: Text(r['ad'].toString()),
                      subtitle: Text('${r['kalori']} kcal • ${r['sure'] ?? ''}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => s.toggleFavoriteRecipe(r),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  foregroundColor: cs.error,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () async {
                  await s.logout();
                  if (!context.mounted) return;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.logout),
                label: Text(AppStrings.of(lang, 'logout')),
              ),
            ],
          ),
        );
      },
    );
  }
}
