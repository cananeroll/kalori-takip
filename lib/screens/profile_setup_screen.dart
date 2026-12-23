// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import '../app_core.dart';
import 'goal_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  final bool isEditing;
  const ProfileSetupScreen({super.key, this.isEditing = false});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  int _step = 0;

  late final TextEditingController _ageCtrl;
  late final TextEditingController _heightCtrl;
  late final TextEditingController _weightCtrl;
  late final TextEditingController _waistCtrl;
  late final TextEditingController _hipCtrl;
  late final TextEditingController _neckCtrl;
  final TextEditingController _customDiseaseCtrl = TextEditingController();
  final TextEditingController _customAllergyCtrl = TextEditingController();

  late String _gender;
  late String _activity;
  late String _eatingHabit;
  late List<String> _selectedDiseases;
  late List<String> _selectedAllergies;

  static const List<String> _diseaseOptions = [
    'Diyabet',
    'Hipertansiyon',
    'Çölyak',
    'Tiroit',
    'Yüksek Kolesterol',
    'Reflü / Gastrit',
  ];

  static const List<String> _allergyOptions = [
    'Gluten',
    'Laktoz',
    'Fıstık / Kuruyemiş',
    'Yumurta',
    'Deniz Ürünleri',
    'Soya',
  ];

  static const List<String> _habitOptions = [
    'Dengeli',
    'Vejetaryen',
    'Vegan',
    'Düşük Karbonhidrat',
    'Yüksek Protein',
    'Akdeniz Tipi',
  ];

  @override
  void initState() {
    super.initState();
    final s = AppState.instance;
    final hasExisting = widget.isEditing || s.profileCompleted;

    _ageCtrl = TextEditingController(
      text: hasExisting ? s.age.toString() : '',
    );
    _heightCtrl = TextEditingController(
      text: hasExisting ? s.heightCm.toStringAsFixed(0) : '',
    );
    _weightCtrl = TextEditingController(
      text: hasExisting ? s.weightKg.toStringAsFixed(1) : '',
    );
    _waistCtrl = TextEditingController(
      text: hasExisting ? s.waistCm.toStringAsFixed(0) : '',
    );
    _hipCtrl = TextEditingController(
      text: hasExisting ? s.hipCm.toStringAsFixed(0) : '',
    );
    _neckCtrl = TextEditingController(
      text: hasExisting ? s.neckCm.toStringAsFixed(0) : '',
    );

    _gender = s.gender;
    _activity = s.activityLevel;
    _eatingHabit = s.eatingHabit;
    _selectedDiseases = List<String>.from(s.diseases);
    _selectedAllergies = List<String>.from(s.allergies);
  }

  @override
  void dispose() {
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _waistCtrl.dispose();
    _hipCtrl.dispose();
    _neckCtrl.dispose();
    _customDiseaseCtrl.dispose();
    _customAllergyCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveAndShowSummary() async {
    final age = int.tryParse(_ageCtrl.text.trim()) ?? 20;
    final height = double.tryParse(_heightCtrl.text.trim().replaceAll(',', '.')) ?? 170;
    final weight = double.tryParse(_weightCtrl.text.trim().replaceAll(',', '.')) ?? 62;
    final waist = double.tryParse(_waistCtrl.text.trim().replaceAll(',', '.')) ?? 70;
    final hip = double.tryParse(_hipCtrl.text.trim().replaceAll(',', '.')) ?? 95;
    final neck = double.tryParse(_neckCtrl.text.trim().replaceAll(',', '.')) ?? 33;

    await AppState.instance.updateProfile(
      newAge: age.clamp(10, 110).toInt(),
      newGender: _gender,
      newHeight: height.clamp(100, 240).toDouble(),
      newWeight: weight.clamp(30, 250).toDouble(),
      newWaist: waist.clamp(40, 200).toDouble(),
      newHip: hip.clamp(50, 200).toDouble(),
      newNeck: neck.clamp(20, 70).toDouble(),
      newActivity: _activity,
      newEatingHabit: _eatingHabit,
      newDiseases: _selectedDiseases,
      newAllergies: _selectedAllergies,
    );

    if (!mounted) return;
    setState(() => _step = 4);
  }

  void _nextStep() {
    if (_step == 0) {
      final age = int.tryParse(_ageCtrl.text.trim());
      final h = double.tryParse(_heightCtrl.text.trim().replaceAll(',', '.'));
      final w = double.tryParse(_weightCtrl.text.trim().replaceAll(',', '.'));
      if (age == null || h == null || w == null || h < 100 || w < 30) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lütfen geçerli yaş, boy ve kilo değerleri girin.')),
        );
        return;
      }
      setState(() => _step = 1);
    } else if (_step < 3) {
      setState(() => _step++);
    } else if (_step == 3) {
      _saveAndShowSummary();
    } else {
      if (widget.isEditing) {
        Navigator.pop(context);
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const GoalScreen()),
        );
      }
    }
  }

  void _prevStep() {
    if (_step > 0) {
      setState(() => _step--);
    } else if (widget.isEditing) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    final lang = s.language;
    final progress = (_step + 1) / 5.0;

    final stepTitles = lang == 'en'
        ? ['Basic Info', 'Body Measurements', 'Activity & Diet', 'Health & Allergies', 'Your Results']
        : ['Temel Bilgiler', 'Vücut Ölçüleri', 'Hareket ve Beslenme', 'Hastalıklar ve Alerjiler', 'Sonuçlarınız'];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing
              ? AppStrings.of(lang, 'edit_profile')
              : (lang == 'en' ? 'Profile Setup' : 'Profil Oluşturma'),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      stepTitles[_step],
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Text('${_step + 1} / 5'),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: progress),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _buildStepBody(lang),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (_step > 0 || widget.isEditing)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _prevStep,
                        child: Text(AppStrings.of(lang, 'back')),
                      ),
                    ),
                  if (_step > 0 || widget.isEditing) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: _nextStep,
                      child: Text(
                        _step == 4
                            ? (widget.isEditing
                                ? AppStrings.of(lang, 'save')
                                : (lang == 'en' ? 'Continue to Goal' : 'Hedef Belirlemeye Geç'))
                            : _step == 3
                                ? (lang == 'en' ? 'Calculate' : 'Hesapla')
                                : AppStrings.of(lang, 'next'),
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
  }

  Widget _buildStepBody(String lang) {
    switch (_step) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lang == 'en' ? 'Gender' : 'Cinsiyet',
                style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              children: [
                ChoiceChip(
                  label: Text(lang == 'en' ? 'Female' : 'Kadın'),
                  selected: _gender == 'female',
                  onSelected: (_) => setState(() => _gender = 'female'),
                ),
                ChoiceChip(
                  label: Text(lang == 'en' ? 'Male' : 'Erkek'),
                  selected: _gender == 'male',
                  onSelected: (_) => setState(() => _gender = 'male'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _ageCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: lang == 'en' ? 'Age' : 'Yaş',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _heightCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: lang == 'en' ? 'Height (cm)' : 'Boy (cm)',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _weightCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: lang == 'en' ? 'Current Weight (kg)' : 'Kilo (kg)',
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        );

      case 1:
        return Column(
          children: [
            TextField(
              controller: _waistCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: lang == 'en' ? 'Waist circumference (cm)' : 'Bel çevresi (cm)',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _hipCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: lang == 'en' ? 'Hip circumference (cm)' : 'Kalça çevresi (cm)',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _neckCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: lang == 'en' ? 'Neck circumference (cm)' : 'Boyun çevresi (cm)',
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        );

      case 2:
        final activities = {
          'sedentary': lang == 'en' ? 'Sedentary (0-1 days/wk)' : 'Hareketsiz (Haftada 0-1 gün)',
          'light': lang == 'en' ? 'Lightly active (1-3 days/wk)' : 'Az hareketli (Haftada 1-3 gün)',
          'moderate': lang == 'en' ? 'Moderately active (3-5 days/wk)' : 'Orta hareketli (Haftada 3-5 gün)',
          'active': lang == 'en' ? 'Very active (6-7 days/wk)' : 'Çok hareketli (Haftada 6-7 gün)',
        };
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lang == 'en' ? 'Weekly Activity Level' : 'Haftalık Hareket Sıklığı',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            ...activities.entries.map(
              (e) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                color: _activity == e.key
                    ? Theme.of(context).colorScheme.primaryContainer
                    : null,
                child: ListTile(
                  title: Text(e.value),
                  trailing: _activity == e.key ? const Icon(Icons.check_circle) : null,
                  onTap: () => setState(() => _activity = e.key),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              lang == 'en' ? 'Eating Habit' : 'Yeme Alışkanlığı',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _habitOptions
                  .map(
                    (h) => ChoiceChip(
                      label: Text(h),
                      selected: _eatingHabit == h,
                      onSelected: (_) => setState(() => _eatingHabit = h),
                    ),
                  )
                  .toList(),
            ),
          ],
        );

      case 3:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lang == 'en' ? 'Health Conditions / Diseases' : 'Hastalıklar (varsa seçin)',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: {
                ..._diseaseOptions,
                ..._selectedDiseases,
              }.map((d) {
                final selected = _selectedDiseases.contains(d);
                return FilterChip(
                  label: Text(d),
                  selected: selected,
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedDiseases.add(d);
                      } else {
                        _selectedDiseases.remove(d);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _customDiseaseCtrl,
                    decoration: InputDecoration(
                      hintText: lang == 'en' ? 'Add other condition...' : 'Başka hastalık ekle...',
                      isDense: true,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: () {
                    final v = _customDiseaseCtrl.text.trim();
                    if (v.isNotEmpty && !_selectedDiseases.contains(v)) {
                      setState(() {
                        _selectedDiseases.add(v);
                        _customDiseaseCtrl.clear();
                      });
                    }
                  },
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              lang == 'en' ? 'Allergies' : 'Alerjiler (varsa seçin)',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: {
                ..._allergyOptions,
                ..._selectedAllergies,
              }.map((a) {
                final selected = _selectedAllergies.contains(a);
                return FilterChip(
                  label: Text(a),
                  selected: selected,
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedAllergies.add(a);
                      } else {
                        _selectedAllergies.remove(a);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _customAllergyCtrl,
                    decoration: InputDecoration(
                      hintText: lang == 'en' ? 'Add other allergy...' : 'Başka alerji ekle...',
                      isDense: true,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: () {
                    final v = _customAllergyCtrl.text.trim();
                    if (v.isNotEmpty && !_selectedAllergies.contains(v)) {
                      setState(() {
                        _selectedAllergies.add(v);
                        _customAllergyCtrl.clear();
                      });
                    }
                  },
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ],
        );

      default:
        final s = AppState.instance;
        final cs = Theme.of(context).colorScheme;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: cs.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      lang == 'en' ? 'Body Mass Index (BMI)' : 'Vücut Kitle İndeksi (VKİ)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.bmi.toStringAsFixed(1),
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: cs.primary,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Chip(label: Text(s.bmiCategory)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      lang == 'en'
                          ? 'Estimated Daily Calorie Need'
                          : 'Günlük Kalori İhtiyacınız',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${s.maintenanceCalories.round()} kcal / ${lang == 'en' ? 'day' : 'gün'}',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      lang == 'en'
                          ? 'Calculated via Mifflin-St Jeor based on your age, height, weight and activity.'
                          : 'Yaş, boy, kilo ve hareket seviyenize göre Mifflin-St Jeor formülü ile hesaplandı.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
    }
  }
}