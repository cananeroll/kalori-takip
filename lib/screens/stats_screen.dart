// ignore_for_file: deprecated_member_use
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../app_core.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  final _weightCtrl = TextEditingController();

  @override
  void dispose() {
    _weightCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveWeight() async {
    final val = double.tryParse(_weightCtrl.text.trim().replaceAll(',', '.'));
    if (val == null || val < 30 || val > 250) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Geçerli bir kilo değeri girin (kg).')),
      );
      return;
    }
    await AppState.instance.addWeightEntry(val);
    _weightCtrl.clear();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Kilo kaydedildi: ${val.toStringAsFixed(1)} kg')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final s = AppState.instance;
        final lang = s.language;
        final cs = Theme.of(context).colorScheme;
        final weights = s.weightHistory;
        final weekly = s.last7DaysCalories;

        final maxCal = weekly.fold<int>(
          s.dailyCalorieGoal,
          (m, e) => ((e['calories'] as int) > m) ? (e['calories'] as int) : m,
        );

        double? minW;
        double? maxW;
        if (weights.isNotEmpty) {
          final vals = weights.map((e) => (e['weight'] as num).toDouble()).toList();
          final lo = vals.reduce((a, b) => a < b ? a : b);
          final hi = vals.reduce((a, b) => a > b ? a : b);
          minW = (lo - 2).clamp(0, 300).toDouble();
          maxW = hi + 2;
        }

        return Scaffold(
          appBar: AppBar(title: Text(AppStrings.of(lang, 'stats'))),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.of(lang, 'weight_entry'),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _weightCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: InputDecoration(
                                isDense: true,
                                hintText: s.weightKg.toStringAsFixed(1),
                                suffixText: 'kg',
                                border: const OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          FilledButton(
                            onPressed: _saveWeight,
                            child: Text(AppStrings.of(lang, 'save')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.of(lang, 'weight_chart'),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 210,
                        child: weights.isEmpty
                            ? Center(
                                child: Text(
                                  lang == 'en'
                                      ? 'Enter your weight to see the chart.'
                                      : 'Grafik için kilo girişi yapın.',
                                ),
                              )
                            : LineChart(
                                LineChartData(
                                  minX: 0,
                                  maxX: weights.length == 1
                                      ? 1
                                      : (weights.length - 1).toDouble(),
                                  minY: minW,
                                  maxY: maxW,
                                  gridData: const FlGridData(show: true),
                                  borderData: FlBorderData(show: false),
                                  titlesData: FlTitlesData(
                                    topTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                    rightTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                    leftTitles: const AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        reservedSize: 40,
                                      ),
                                    ),
                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        interval: 1,
                                        getTitlesWidget: (value, meta) {
                                          final idx = value.toInt();
                                          if (value != idx.toDouble() ||
                                              idx < 0 ||
                                              idx >= weights.length) {
                                            return const SizedBox.shrink();
                                          }
                                          final date = weights[idx]['date'].toString();
                                          final short = date.length >= 10
                                              ? date.substring(5)
                                              : date;
                                          return Padding(
                                            padding: const EdgeInsets.only(top: 6),
                                            child: Text(
                                              short,
                                              style: const TextStyle(fontSize: 10),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  lineBarsData: [
                                    LineChartBarData(
                                      spots: List.generate(
                                        weights.length,
                                        (i) => FlSpot(
                                          i.toDouble(),
                                          (weights[i]['weight'] as num).toDouble(),
                                        ),
                                      ),
                                      isCurved: true,
                                      color: cs.primary,
                                      barWidth: 3,
                                      dotData: const FlDotData(show: true),
                                      belowBarData: BarAreaData(
                                        show: true,
                                        color: cs.primary.withValues(alpha: 0.15),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.of(lang, 'weekly_calories'),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 220,
                        child: BarChart(
                          BarChartData(
                            maxY: (maxCal * 1.2).ceilToDouble(),
                            gridData: const FlGridData(show: true),
                            borderData: FlBorderData(show: false),
                            titlesData: FlTitlesData(
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              leftTitles: const AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 44,
                                ),
                              ),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    final idx = value.toInt();
                                    if (idx < 0 || idx >= weekly.length) {
                                      return const SizedBox.shrink();
                                    }
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(
                                        weekly[idx]['label'].toString(),
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            barGroups: List.generate(weekly.length, (i) {
                              final cal = (weekly[i]['calories'] as int).toDouble();
                              final overGoal = cal > s.dailyCalorieGoal;
                              return BarChartGroupData(
                                x: i,
                                barRods: [
                                  BarChartRodData(
                                    toY: cal,
                                    width: 18,
                                    color: overGoal ? cs.error : cs.primary,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ],
                              );
                            }),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
