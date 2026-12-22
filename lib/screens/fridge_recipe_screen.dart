// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import '../app_core.dart';
import '../gemini_service.dart';

class FridgeRecipeScreen extends StatefulWidget {
  const FridgeRecipeScreen({super.key});

  @override
  State<FridgeRecipeScreen> createState() => _FridgeRecipeScreenState();
}

class _FridgeRecipeScreenState extends State<FridgeRecipeScreen> {
  final _ingredientCtrl = TextEditingController();
  final _maxCalCtrl = TextEditingController();
  final _maxTimeCtrl = TextEditingController();

  final List<String> _ingredients = [];
  String _selectedMealFilter = '';
  bool _isLoading = false;
  String? _errorMsg;
  List<JsonMap> _recipes = [];

  @override
  void dispose() {
    _ingredientCtrl.dispose();
    _maxCalCtrl.dispose();
    _maxTimeCtrl.dispose();
    super.dispose();
  }

  void _addIngredientsFromInput() {
    final raw = _ingredientCtrl.text.trim();
    if (raw.isEmpty) return;
    setState(() {
      for (final p in raw.split(',')) {
        final item = p.trim();
        if (item.isNotEmpty && !_ingredients.contains(item)) {
          _ingredients.add(item);
        }
      }
      _ingredientCtrl.clear();
    });
  }

  Future<void> _fetchRecipes() async {
    _addIngredientsFromInput();
    if (_ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen en az bir malzeme girin (örn. yumurta, domates).'),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMsg = null;
      _recipes = [];
    });

    try {
      final state = AppState.instance;
      final results = await GeminiService.suggestFridgeRecipes(
        ingredients: _ingredients,
        state: state,
        mealType: _selectedMealFilter.isEmpty
            ? null
            : AppStrings.mealLabel(state.language, _selectedMealFilter),
        maxCalories: int.tryParse(_maxCalCtrl.text.trim()),
        maxPrepMinutes: int.tryParse(_maxTimeCtrl.text.trim()),
      );
      if (!mounted) return;
      setState(() {
        _recipes = results;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMsg = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final s = AppState.instance;
        final lang = s.language;
        final cs = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(title: Text(AppStrings.of(lang, 'fridge_recipe'))),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                lang == 'en' ? 'What do you have in your fridge?' : 'Elinde neler var?',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ingredientCtrl,
                      onSubmitted: (_) => _addIngredientsFromInput(),
                      decoration: InputDecoration(
                        hintText: lang == 'en'
                            ? 'egg, tomato, cheese...'
                            : 'yumurta, domates, peynir...',
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _addIngredientsFromInput,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              if (_ingredients.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: _ingredients
                      .map(
                        (ing) => InputChip(
                          label: Text(ing),
                          onDeleted: () => setState(() => _ingredients.remove(ing)),
                        ),
                      )
                      .toList(),
                ),
              ],
              const SizedBox(height: 14),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(
                  lang == 'en' ? 'Optional Filters' : 'İsteğe Bağlı Filtreler',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                children: [
                  Wrap(
                    spacing: 8,
                    children: ['', 'breakfast', 'lunch', 'dinner', 'snack'].map((type) {
                      final label = type.isEmpty
                          ? (lang == 'en' ? 'Any' : 'Fark etmez')
                          : AppStrings.mealLabel(lang, type);
                      return ChoiceChip(
                        label: Text(label),
                        selected: _selectedMealFilter == type,
                        onSelected: (_) => setState(() => _selectedMealFilter = type),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _maxCalCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            isDense: true,
                            labelText: lang == 'en' ? 'Max kcal' : 'En fazla kalori',
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _maxTimeCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            isDense: true,
                            labelText: lang == 'en' ? 'Max min' : 'En fazla süre (dk)',
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                lang == 'en'
                    ? 'Profile info (goal, allergies, conditions) is automatically sent to AI.'
                    : 'Profil bilgileriniz (hedef, alerji, hastalıklar) öneriye otomatik eklenir.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _isLoading ? null : _fetchRecipes,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.auto_awesome),
                label: Text(AppStrings.of(lang, 'suggest_recipe')),
              ),
              const SizedBox(height: 16),
              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                ),
              if (_errorMsg != null && !_isLoading)
                Card(
                  color: cs.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      _errorMsg!,
                      style: TextStyle(color: cs.onErrorContainer),
                    ),
                  ),
                ),
              ..._recipes.map((recipe) {
                final title = recipe['ad'].toString();
                final kcal = (recipe['kalori'] as num).toInt();
                final sure = recipe['sure']?.toString() ?? '';
                final malzemeler = (recipe['malzemeler'] as List).cast<String>();
                final adimlar = (recipe['adimlar'] as List).cast<String>();
                final isFav = s.isRecipeFavorite(title);

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ),
                            Chip(label: Text('$kcal kcal')),
                          ],
                        ),
                        if (sure.isNotEmpty)
                          Text(sure, style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 10),
                        Text(
                          lang == 'en' ? 'Ingredients:' : 'Malzemeler:',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        ...malzemeler.map((m) => Text('• $m')),
                        const SizedBox(height: 10),
                        Text(
                          lang == 'en' ? 'Steps:' : 'Hazırlanışı:',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        ...List.generate(
                          adimlar.length,
                          (i) => Text('${i + 1}. ${adimlar[i]}'),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () async {
                                  final mealType = _selectedMealFilter.isEmpty
                                      ? 'dinner'
                                      : _selectedMealFilter;
                                  await s.addMeal(
                                    name: title,
                                    calories: kcal,
                                    mealType: mealType,
                                  );
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('$title ($kcal kcal) öğüne eklendi!'),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.add),
                                label: Text(AppStrings.of(lang, 'add_to_meal')),
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              onPressed: () => s.toggleFavoriteRecipe(recipe),
                              icon: Icon(
                                isFav ? Icons.favorite : Icons.favorite_border,
                                color: isFav ? Colors.redAccent : null,
                              ),
                              label: Text(
                                isFav
                                    ? AppStrings.of(lang, 'saved_favorite')
                                    : AppStrings.of(lang, 'save_favorite'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
