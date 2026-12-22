// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import '../app_core.dart';
import 'camera_screen.dart';
class AddFoodScreen extends StatefulWidget {
  final String initialMealType;
  const AddFoodScreen({super.key, this.initialMealType = 'lunch'});

  @override
  State<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends State<AddFoodScreen> {
  final _searchCtrl = TextEditingController();
  final _amountCtrl = TextEditingController(text: '1');
  final _customNameCtrl = TextEditingController();
  final _customCalCtrl = TextEditingController();

  late String _mealType;
  bool _useGrams = false;
  FoodItem? _selectedFood;

  @override
  void initState() {
    super.initState();
    _mealType = widget.initialMealType;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _amountCtrl.dispose();
    _customNameCtrl.dispose();
    _customCalCtrl.dispose();
    super.dispose();
  }

  double get _amountValue =>
      double.tryParse(_amountCtrl.text.trim().replaceAll(',', '.')) ?? 0;

  int get _calculatedCalories {
    final food = _selectedFood;
    if (food == null) return 0;
    if (_useGrams) {
      return ((_amountValue / 100.0) * food.kcalPer100g).round();
    }
    return ((_amountValue * food.portionGrams / 100.0) * food.kcalPer100g).round();
  }

  double get _calculatedGrams {
    final food = _selectedFood;
    if (food == null) return 0;
    return _useGrams ? _amountValue : _amountValue * food.portionGrams;
  }

  Future<void> _addSelectedFood() async {
    final food = _selectedFood;
    final kcal = _calculatedCalories;
    if (food == null || kcal <= 0) return;

    final lang = AppState.instance.language;
    await AppState.instance.addMeal(
      name: food.displayName(lang),
      calories: kcal,
      grams: _calculatedGrams,
      mealType: _mealType,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${food.displayName(lang)} ($kcal kcal) eklendi.')),
    );
    Navigator.pop(context);
  }

  void _openCustomFoodDialog() {
    _customNameCtrl.clear();
    _customCalCtrl.clear();
    final lang = AppState.instance.language;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(lang == 'en' ? 'Add Custom Food' : 'Manuel Yiyecek Ekle'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _customNameCtrl,
              decoration: InputDecoration(
                labelText: lang == 'en' ? 'Food name' : 'Yiyecek adı',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _customCalCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Kalori (kcal)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.of(lang, 'cancel')),
          ),
          FilledButton(
            onPressed: () async {
              final name = _customNameCtrl.text.trim();
              final cal = int.tryParse(_customCalCtrl.text.trim());
              if (name.isNotEmpty && cal != null && cal > 0) {
                await AppState.instance.addMeal(
                  name: name,
                  calories: cal,
                  mealType: _mealType,
                );
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (!mounted) return;
                Navigator.pop(context);
              }
            },
            child: Text(AppStrings.of(lang, 'save')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = AppState.instance.language;
    final query = _searchCtrl.text.trim().toLowerCase();
    final filtered = kFoodDatabase.where((f) {
      if (query.isEmpty) return true;
      return f.nameTr.toLowerCase().contains(query) ||
          f.nameEn.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.of(lang, 'add_food')),
        actions: [
          IconButton(
         tooltip: lang == 'en' ? 'AI Camera' : 'Kamera ile Tara',
         icon: const Icon(Icons.camera_alt_outlined),
         onPressed: () {
           Navigator.push(
             context,
             MaterialPageRoute(builder: (_) => const CameraScreen()),
           );
         },
       ),
          TextButton.icon(
            onPressed: _openCustomFoodDialog,
            icon: const Icon(Icons.edit_outlined),
            label: Text(lang == 'en' ? 'Custom' : 'Manuel'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: AppStrings.of(lang, 'search_food'),
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: ['breakfast', 'lunch', 'dinner', 'snack'].map((type) {
                    return ChoiceChip(
                      label: Text(AppStrings.mealLabel(lang, type)),
                      selected: _mealType == type,
                      onSelected: (_) => setState(() => _mealType = type),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          if (_selectedFood != null)
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _selectedFood!.displayName(lang),
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                        Text(
                          '$_calculatedCalories kcal',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: Text(
                            '${AppStrings.of(lang, 'portion')} (${_selectedFood!.portionLabel(lang)})',
                          ),
                          selected: !_useGrams,
                          onSelected: (_) {
                            setState(() {
                              _useGrams = false;
                              _amountCtrl.text = '1';
                            });
                          },
                        ),
                        ChoiceChip(
                          label: Text(AppStrings.of(lang, 'gram')),
                          selected: _useGrams,
                          onSelected: (_) {
                            setState(() {
                              _useGrams = true;
                              _amountCtrl.text = '100';
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _amountCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              isDense: true,
                              filled: true,
                              labelText: _useGrams
                                  ? AppStrings.of(lang, 'gram')
                                  : AppStrings.of(lang, 'portion'),
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        FilledButton(
                          onPressed: _calculatedCalories > 0 ? _addSelectedFood : null,
                          child: Text(AppStrings.of(lang, 'add_to_meal')),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final item = filtered[index];
                final selected = _selectedFood == item;
                return ListTile(
                  selected: selected,
                  leading: const Icon(Icons.restaurant_outlined),
                  title: Text(item.displayName(lang)),
                  subtitle: Text(
                    '100g: ${item.kcalPer100g.round()} kcal • ${item.portionLabel(lang)}',
                  ),
                  trailing: selected
                      ? const Icon(Icons.check_circle)
                      : const Icon(Icons.chevron_right),
                  onTap: () {
                    setState(() {
                      _selectedFood = item;
                      _amountCtrl.text = _useGrams ? '100' : '1';
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
