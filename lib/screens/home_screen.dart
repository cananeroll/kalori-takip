// ignore_for_file: deprecated_member_use
import 'dart:io';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../app_core.dart';
import 'add_food_screen.dart';
import 'fridge_recipe_screen.dart';
import 'notifications_screen.dart';
import 'recommendations_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onOpenCameraTab;
  const HomeScreen({super.key, this.onOpenCameraTab});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final s = AppState.instance;
        final lang = s.language;
        final cs = Theme.of(context).colorScheme;
        final consumed = s.todayCalories;
        final goal = s.dailyCalorieGoal > 0 ? s.dailyCalorieGoal : 2000;
        final remaining = (goal - consumed).clamp(0, goal).toInt();
        final over = consumed > goal;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              '${AppStrings.of(lang, 'hello')}, ${s.userName.isEmpty ? s.userEmail : s.userName}',
            ),
            actions: [
              IconButton(
                tooltip: AppStrings.of(lang, 'notifications'),
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                  );
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppStrings.of(lang, 'daily_goal'),
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Chip(
                            avatar: const Icon(Icons.local_fire_department, size: 16),
                            label: Text(
                              lang == 'en'
                                  ? '${s.loggingStreakDays}d streak'
                                  : '${s.loggingStreakDays} gün seri',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 180,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            PieChart(
                              PieChartData(
                                startDegreeOffset: -90,
                                centerSpaceRadius: 58,
                                sectionsSpace: 2,
                                sections: [
                                  PieChartSectionData(
                                    value: consumed == 0 ? 0.01 : consumed.toDouble(),
                                    color: over ? cs.error : cs.primary,
                                    radius: 18,
                                    showTitle: false,
                                  ),
                                  PieChartSectionData(
                                    value: remaining == 0 && consumed > 0
                                        ? 0.01
                                        : remaining.toDouble(),
                                    color: cs.surfaceContainerHighest,
                                    radius: 18,
                                    showTitle: false,
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  over ? '+${consumed - goal}' : '$remaining',
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: over ? cs.error : cs.primary,
                                      ),
                                ),
                                Text(
                                  over
                                      ? (lang == 'en' ? 'kcal over' : 'kcal fazla')
                                      : 'kcal ${AppStrings.of(lang, 'remaining').toLowerCase()}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _statCol(context, AppStrings.of(lang, 'consumed'), '$consumed kcal'),
                          _statCol(context, AppStrings.of(lang, 'daily_goal'), '$goal kcal'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddFoodScreen()),
                  );
                },
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                icon: const Icon(Icons.add_circle_outline),
                label: Text('+ ${AppStrings.of(lang, 'add_food')}'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Card(
                      color: cs.secondaryContainer,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const FridgeRecipeScreen()),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            children: [
                              Icon(Icons.kitchen_outlined, color: cs.onSecondaryContainer),
                              const SizedBox(height: 6),
                              Text(
                                AppStrings.of(lang, 'fridge_recipe'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Card(
                      color: cs.tertiaryContainer,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const RecommendationsScreen()),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            children: [
                              Icon(Icons.lightbulb_outline, color: cs.onTertiaryContainer),
                              const SizedBox(height: 6),
                              Text(
                                AppStrings.of(lang, 'recommendations'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.water_drop, color: Colors.blue, size: 32),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.of(lang, 'water_tracking'),
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            Text('${s.todayWater} / ${s.dailyWaterGoal} ${AppStrings.of(lang, 'glasses')}'),
                            const SizedBox(height: 6),
                            LinearProgressIndicator(
                              value: (s.todayWater / s.dailyWaterGoal).clamp(0.0, 1.0).toDouble(),
                              color: Colors.blue,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.outlined(
                        onPressed: () => s.changeWater(-1),
                        icon: const Icon(Icons.remove),
                      ),
                      const SizedBox(width: 4),
                      IconButton.filled(
                        onPressed: () => s.changeWater(1),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ...['breakfast', 'lunch', 'dinner', 'snack'].map(
                (type) => _buildMealSection(context, s, type),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _statCol(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 2),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  Widget _buildMealSection(BuildContext context, AppState s, String mealType) {
    final lang = s.language;
    final items = s.mealsForType(mealType);
    final sectionTotal = items.fold<int>(
      0,
      (sum, m) => sum + ((m['calories'] as num?)?.toInt() ?? 0),
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.mealLabel(lang, mealType),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Row(
                  children: [
                    Text(
                      '$sectionTotal kcal',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, size: 20),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddFoodScreen(initialMealType: mealType),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  AppStrings.of(lang, 'no_meals_today'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            else
              ...items.map((meal) {
                final imagePath = meal['imagePath']?.toString();
                final hasImg = imagePath != null &&
                    imagePath.isNotEmpty &&
                    File(imagePath).existsSync();
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: hasImg
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.file(
                            File(imagePath),
                            width: 40,
                            height: 40,
                            fit: BoxFit.cover,
                            errorBuilder: (ctx, err, stack) =>
                                const Icon(Icons.fastfood_outlined),
                          ),
                        )
                      : const Icon(Icons.fastfood_outlined),
                  title: Text(meal['name'].toString()),
                  subtitle: ((meal['grams'] as num?) ?? 0) > 0
                      ? Text('${(meal['grams'] as num).toStringAsFixed(0)} g')
                      : null,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${meal['calories']} kcal'),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 20),
                        onPressed: () => s.deleteMealById(meal['id'].toString()),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
