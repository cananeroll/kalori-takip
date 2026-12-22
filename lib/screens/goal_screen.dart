// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import '../app_core.dart';
import 'main_shell.dart';

class GoalScreen extends StatefulWidget {
  final bool isEditing;
  const GoalScreen({super.key, this.isEditing = false});

  @override
  State<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends State<GoalScreen> {
  late TextEditingController _targetWeightCtrl;
  late int _weeks;

  static const List<int> _weekOptions = [4, 8, 12, 16, 24];

  @override
  void initState() {
    super.initState();
    final s = AppState.instance;
    _targetWeightCtrl = TextEditingController(
      text: s.targetWeightKg.toStringAsFixed(1),
    );
    _weeks = _weekOptions.contains(s.targetWeeks) ? s.targetWeeks : 8;
  }

  @override
  void dispose() {
    _targetWeightCtrl.dispose();
    super.dispose();
  }

  double get _parsedTarget =>
      double.tryParse(_targetWeightCtrl.text.trim().replaceAll(',', '.')) ??
      AppState.instance.weightKg;

  Future<void> _saveGoal() async {
    final target = double.tryParse(_targetWeightCtrl.text.trim().replaceAll(',', '.'));
    if (target == null || target < 30 || target > 250) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen geçerli bir hedef kilo girin.')),
      );
      return;
    }

    await AppState.instance.updateGoal(
      newTargetWeight: target,
      newTargetWeeks: _weeks,
    );
    if (!mounted) return;

    if (widget.isEditing) {
      Navigator.pop(context);
    } else {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainShell()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    final lang = s.language;
    final recommended = s.calculateRecommendedCalories(
      targetKg: _parsedTarget,
      weeks: _weeks,
    );
    final diff = _parsedTarget - s.weightKg;
    final weeklyRate = diff.abs() / _weeks;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(lang == 'en' ? 'Your Goal' : 'Hedef Belirle'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.monitor_weight_outlined),
                title: Text(lang == 'en' ? 'Current Weight' : 'Mevcut Kilonuz'),
                trailing: Text(
                  '${s.weightKg.toStringAsFixed(1)} kg',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _targetWeightCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: lang == 'en' ? 'Target Weight (kg)' : 'Hedef Kilo (kg)',
                prefixIcon: const Icon(Icons.flag_outlined),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              lang == 'en' ? 'Target Duration' : 'Ulaşmak İstediğiniz Süre',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _weekOptions.map((w) {
                return ChoiceChip(
                  label: Text(lang == 'en' ? '$w weeks' : '$w hafta'),
                  selected: _weeks == w,
                  onSelected: (_) => setState(() => _weeks = w),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Card(
              color: cs.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      lang == 'en'
                          ? 'Recommended Daily Calorie Goal'
                          : 'Önerilen Günlük Kalori Hedefi',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$recommended kcal',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: cs.primary,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      lang == 'en'
                          ? 'Estimated change: ${weeklyRate.toStringAsFixed(2)} kg / week'
                          : 'Tahmini değişim: haftada ${weeklyRate.toStringAsFixed(2)} kg',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (weeklyRate > 1.0) ...[
                      const SizedBox(height: 8),
                      Text(
                        lang == 'en'
                            ? 'Note: Changing more than 1 kg/week is fast; consider a longer duration.'
                            : 'Not: Haftada 1 kg üzeri hızlı bir hedeftir, daha uzun bir süre seçebilirsiniz.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: cs.error, fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saveGoal,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(
                widget.isEditing
                    ? AppStrings.of(lang, 'save')
                    : (lang == 'en' ? 'Start Tracking' : 'Takibe Başla'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
