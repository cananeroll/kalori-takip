// ignore_for_file: deprecated_member_use
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../app_core.dart';
import '../gemini_service.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _imageFile;
  bool _isLoading = false;
  String? _errorMsg;
  String _mealType = 'lunch';
  List<JsonMap> _detectedItems = [];

  int get _totalCalories => _detectedItems.fold<int>(
        0,
        (sum, item) => sum + ((item['calories'] as num?)?.toInt() ?? 0),
      );

  Future<void> _pickAndAnalyze(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      if (file == null || !mounted) return;

      setState(() {
        _imageFile = File(file.path);
        _isLoading = true;
        _errorMsg = null;
        _detectedItems = [];
      });

      final items = await GeminiService.analyzeFoodPhoto(
        _imageFile!,
        lang: AppState.instance.language,
      );
      if (!mounted) return;

      setState(() {
        _detectedItems = items;
        _isLoading = false;
        if (items.isEmpty) {
          _errorMsg = AppState.instance.language == 'en'
              ? 'No food detected in this image.'
              : 'Bu fotoğrafta yiyecek tespit edilemedi.';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMsg = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _editItem(int index) {
    final item = _detectedItems[index];
    final nameCtrl = TextEditingController(text: item['name'].toString());
    final gramsCtrl = TextEditingController(
      text: (item['grams'] as num).toStringAsFixed(0),
    );
    final kcalPerGram = (item['kcalPerGram'] as num?)?.toDouble() ?? 1.0;
    final lang = AppState.instance.language;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(lang == 'en' ? 'Edit Item' : 'Yiyeceği Düzenle'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: lang == 'en' ? 'Food name' : 'Yemek adı',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: gramsCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: lang == 'en' ? 'Weight (grams)' : 'Gramaj (g)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.of(lang, 'cancel')),
          ),
          FilledButton(
            onPressed: () {
              final newName = nameCtrl.text.trim();
              final newGrams =
                  double.tryParse(gramsCtrl.text.trim().replaceAll(',', '.')) ??
                      (item['grams'] as num).toDouble();
              if (newName.isNotEmpty && newGrams > 0) {
                setState(() {
                  _detectedItems[index] = {
                    'name': newName,
                    'grams': newGrams,
                    'calories': (newGrams * kcalPerGram).round(),
                    'kcalPerGram': kcalPerGram,
                  };
                });
              }
              Navigator.pop(ctx);
            },
            child: Text(AppStrings.of(lang, 'save')),
          ),
        ],
      ),
    );
  }

  Future<void> _addAllToMeal() async {
    if (_detectedItems.isEmpty) return;
    final state = AppState.instance;
    final count = _detectedItems.length;
    final total = _totalCalories;
    for (final item in _detectedItems) {
      await state.addMeal(
        name: item['name'].toString(),
        calories: (item['calories'] as num).toInt(),
        grams: (item['grams'] as num).toDouble(),
        mealType: _mealType,
        imagePath: _imageFile?.path,
      );
    }
    if (!mounted) return;
    final lang = state.language;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          lang == 'en'
              ? 'Added $count item(s) ($total kcal)!'
              : '$count yemek ($total kcal) öğüne eklendi!',
        ),
      ),
    );
    setState(() {
      _detectedItems = [];
      _imageFile = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final lang = AppState.instance.language;
        final cs = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              lang == 'en' ? 'AI Calorie Camera' : 'Yapay Zeka ile Kalori Bul',
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                height: 220,
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                ),
                clipBehavior: Clip.antiAlias,
                child: _imageFile != null
                    ? Image.file(
                        _imageFile!,
                        width: double.infinity,
                        height: 220,
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, err, stack) => const Center(
                          child: Icon(Icons.broken_image_outlined, size: 48),
                        ),
                      )
                    : Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.camera_enhance_outlined,
                                size: 56, color: cs.onSurfaceVariant),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                lang == 'en'
                                    ? 'Take a photo of your plate or pick from gallery'
                                    : 'Tabağınızın fotoğrafını çekin veya galeriden seçin',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _isLoading
                          ? null
                          : () => _pickAndAnalyze(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt),
                      label: Text(AppStrings.of(lang, 'take_photo')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isLoading
                          ? null
                          : () => _pickAndAnalyze(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(AppStrings.of(lang, 'pick_gallery')),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_isLoading)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 12),
                        Text(
                          lang == 'en'
                              ? 'Gemini AI is analyzing your plate...'
                              : 'Yapay zeka tabağınızı analiz ediyor...',
                        ),
                      ],
                    ),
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
              if (_detectedItems.isNotEmpty && !_isLoading) ...[
                Text(
                  lang == 'en'
                      ? 'Detected Foods (tap edit to adjust)'
                      : 'Tespit Edilen Yemekler',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                ...List.generate(_detectedItems.length, (index) {
                  final item = _detectedItems[index];
                  return Card(
                    child: ListTile(
                      title: Text(item['name'].toString()),
                      subtitle: Text(
                        '${(item['grams'] as num).toStringAsFixed(0)} g • ${item['calories']} kcal',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _editItem(index),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => setState(() => _detectedItems.removeAt(index)),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 12),
                Card(
                  color: cs.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          lang == 'en'
                              ? 'Total Estimated Calories'
                              : 'Toplam Tahmini Kalori',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '$_totalCalories kcal',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: cs.primary,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: ['breakfast', 'lunch', 'dinner', 'snack'].map((t) {
                    return ChoiceChip(
                      label: Text(AppStrings.mealLabel(lang, t)),
                      selected: _mealType == t,
                      onSelected: (_) => setState(() => _mealType = t),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _addAllToMeal,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.check),
                  label: Text(AppStrings.of(lang, 'add_to_meal')),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
