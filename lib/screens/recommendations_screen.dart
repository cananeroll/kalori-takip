// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import '../app_core.dart';

class RecommendationsScreen extends StatelessWidget {
  const RecommendationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    final lang = s.language;
    final cs = Theme.of(context).colorScheme;
    final losing = s.targetWeightKg < s.weightKg;
    final gaining = s.targetWeightKg > s.weightKg;

    final List<String> foodTips = [];
    if (losing) {
      foodTips.add(lang == 'en'
          ? 'Prioritize lean protein (eggs, chicken breast, lentils) to stay full in a calorie deficit.'
          : 'Kalori açığında tok kalmak için yüksek proteinli ve lifli besinlere (yumurta, tavuk göğsü, mercimek) öncelik verin.');
      foodTips.add(lang == 'en'
          ? 'Fill half your plate with leafy greens and low-calorie vegetables.'
          : 'Tabağınızın yarısını mevsim yeşillikleri ve düşük kalorili sebzelerle doldurun.');
    } else if (gaining) {
      foodTips.add(lang == 'en'
          ? 'Add calorie-dense healthy fats like walnuts, olive oil, and peanut butter.'
          : 'Sağlıklı kilo artışı için ceviz, badem, zeytinyağı ve fıstık ezmesi gibi kaliteli enerji kaynakları ekleyin.');
      foodTips.add(lang == 'en'
          ? 'Include complex carbs (oats, bulgur, whole grain pasta) alongside protein.'
          : 'Öğünlerde proteinin yanında yulaf, bulgur ve tam buğday makarna gibi kompleks karbonhidratlara yer verin.');
    } else {
      foodTips.add(lang == 'en'
          ? 'Keep balanced plates with protein, healthy fats, and seasonal vegetables.'
          : 'Kilonuzu korumak için protein, sağlıklı yağ ve sebze dengesini her ana öğünde koruyun.');
    }

    for (final d in s.diseases) {
      final low = d.toLowerCase();
      if (low.contains('diyabet')) {
        foodTips.add(lang == 'en'
            ? 'Diabetes note: Prefer low glycemic index foods (bulgur, oats, legumes) over refined sugar.'
            : 'Diyabet için: Beyaz un ve şeker yerine düşük glisemik indeksli tam tahıllar ve baklagilleri tercih edin.');
      } else if (low.contains('hipertansiyon')) {
        foodTips.add(lang == 'en'
            ? 'Hypertension note: Limit salt intake and favor potassium-rich vegetables.'
            : 'Hipertansiyon için: Günlük tuz tüketimini azaltın, potasyum açısından zengin sebzeleri artırın.');
      } else if (low.contains('çölyak')) {
        foodTips.add(lang == 'en'
            ? 'Celiac note: Stick strictly to gluten-free grains (rice, quinoa, buckwheat).'
            : 'Çölyak için: Buğday, arpa ve çavdar yerine karabuğday, kinoa ve pirinç tercih edin.');
      } else if (low.contains('kolesterol')) {
        foodTips.add(lang == 'en'
            ? 'Cholesterol note: Limit saturated fats; add oats, flaxseed, and grilled fish.'
            : 'Kolesterol için: Doymuş yağları sınırlayıp yulaf, zeytinyağı ve ızgara balığa ağırlık verin.');
      }
    }

    final recipes = [
      {
        'title': lang == 'en' ? 'High-Protein Chickpea Salad' : 'Proteinli Nohut & Yoğurt Kasesi',
        'kcal': '360 kcal',
        'desc': lang == 'en'
            ? 'Boiled chickpeas, cucumber, parsley, lemon, olive oil, and yogurt.'
            : 'Haşlanmış nohut, salatalık, maydanoz, limon, 1 tatlı kaşığı zeytinyağı ve yoğurt.',
      },
      {
        'title': lang == 'en' ? 'Oat & Egg Savory Omelet' : 'Yulaflı Sebzeli Omlet',
        'kcal': '310 kcal',
        'desc': lang == 'en'
            ? '2 eggs, 2 tbsp oats, spinach, cherry tomatoes.'
            : '2 yumurta, 2 yemek kaşığı yulaf, ıspanak ve çeri domates ile pratik kahvaltı.',
      },
      {
        'title': lang == 'en' ? 'Baked Salmon & Broccoli' : 'Fırında Somon ve Brokoli',
        'kcal': '440 kcal',
        'desc': lang == 'en'
            ? '150g salmon fillet baked with garlic, lemon slices, and steamed broccoli.'
            : '150g somon fileto, limon dilimleri, sarımsak ve buharda brokoli.',
      },
    ];

    final exercises = [
      {
        'title': lang == 'en' ? 'Brisk Walking' : 'Tempolu Yürüyüş',
        'detail': lang == 'en' ? '35-45 min • ~220 kcal' : '35-45 dk • ~220 kcal',
      },
      {
        'title': lang == 'en' ? 'Core & Bodyweight Circuit' : 'Karın ve Vücut Ağırlığı Antrenmanı',
        'detail': lang == 'en'
            ? 'Plank, squats, lunges (3 sets x 12) • 20 min'
            : 'Plank, squat, lunge (3 set x 12) • 20 dk',
      },
      {
        'title': lang == 'en' ? 'Full-Body Stretching' : 'Esneme ve Mobilite',
        'detail': lang == 'en' ? '15 min post-workout recovery' : '15 dk antrenman sonrası toparlanma',
      },
    ];

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.of(lang, 'recommendations'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: cs.primaryContainer,
            child: ListTile(
              leading: const Icon(Icons.track_changes),
              title: Text(s.goalSummaryText),
              subtitle: Text(
                '${AppStrings.of(lang, 'daily_goal')}: ${s.dailyCalorieGoal} kcal • VKİ: ${s.bmi.toStringAsFixed(1)} (${s.bmiCategory})',
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            lang == 'en' ? 'Nutrition Recommendations' : 'Besin Önerileri',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...foodTips.map(
            (tip) => Card(
              child: ListTile(
                leading: Icon(Icons.eco_outlined, color: cs.primary),
                title: Text(tip),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            lang == 'en' ? 'Healthy Recipes' : 'Sağlıklı Tarifler',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...recipes.map(
            (r) => Card(
              child: ListTile(
                leading: const Icon(Icons.soup_kitchen_outlined),
                title: Text(r['title']!),
                subtitle: Text(r['desc']!),
                trailing: Chip(label: Text(r['kcal']!)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            lang == 'en' ? 'Exercise Suggestions' : 'Egzersiz Önerileri',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...exercises.map(
            (ex) => Card(
              child: ListTile(
                leading: const Icon(Icons.fitness_center),
                title: Text(ex['title']!),
                subtitle: Text(ex['detail']!),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cs.errorContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: cs.error),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    AppStrings.of(lang, 'medical_disclaimer'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
