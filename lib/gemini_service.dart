import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'app_core.dart';
import 'secrets.dart';

class GeminiService {
  static const List<String> _models = [
    'gemini-4-hydrogen',
    'gemini-3.8-flash',
    'gemini-3.5-flash-lite',
  ];

  static String _extractJson(String raw) {
    var text = raw.trim();
    if (text.startsWith('```json')) {
      text = text.substring(7);
    } else if (text.startsWith('```')) {
      text = text.substring(3);
    }
    if (text.endsWith('```')) {
      text = text.substring(0, text.length - 3);
    }
    text = text.trim();
    if (text.startsWith('{') || text.startsWith('[')) {
      return text;
    }
    final firstBrace = text.indexOf('{');
    final firstBracket = text.indexOf('[');
    if (firstBracket >= 0 && (firstBrace < 0 || firstBracket < firstBrace)) {
      final last = text.lastIndexOf(']');
      if (last > firstBracket) return text.substring(firstBracket, last + 1);
    }
    if (firstBrace >= 0) {
      final last = text.lastIndexOf('}');
      if (last > firstBrace) return text.substring(firstBrace, last + 1);
    }
    return text;
  }

  static Future<String> _callGemini(JsonMap body) async {
    if (geminiApiKey.trim().isEmpty ||
        geminiApiKey == 'BURAYA_API_ANAHTARINI_YAPISTIR' ||
        geminiApiKey == 'YOUR_GEMINI_API_KEY_HERE') {
      throw Exception(
        'Gemini API anahtarı boş. lib/secrets.dart içine Google AI Studio anahtarını yapıştır.',
      );
    }
    String lastError = 'API hatası';
    for (final model in _models) {
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$geminiApiKey',
      );
      try {
        final response = await http
            .post(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(body),
            )
            .timeout(const Duration(seconds: 45));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body) as JsonMap;
          final candidates = data['candidates'] as List?;
          if (candidates != null && candidates.isNotEmpty) {
            final parts = candidates[0]['content']?['parts'] as List?;
            if (parts != null && parts.isNotEmpty) {
              final text = parts[0]['text']?.toString() ?? '';
              if (text.isNotEmpty) return text;
            }
          }
          lastError = 'Model boş yanıt döndürdü ($model).';
        } else {
          final snippet = response.body.length > 180
              ? response.body.substring(0, 180)
              : response.body;
          lastError = 'HTTP ${response.statusCode} ($model): $snippet';
          if (response.statusCode == 403) break;
        }
      } catch (e) {
        lastError = '$model hatası: $e';
      }
    }
    throw Exception(lastError);
  }

  static Future<List<JsonMap>> analyzeFoodPhoto(
    File imageFile, {
    required String lang,
  }) async {
    final base64Image = base64Encode(await imageFile.readAsBytes());
    final low = imageFile.path.toLowerCase();
    final mime = low.endsWith('.png')
        ? 'image/png'
        : (low.endsWith('.webp') ? 'image/webp' : 'image/jpeg');

    final prompt = lang == 'en'
        ? 'Identify all foods in this photo and estimate grams and calories (kcal). '
            'Return ONLY valid JSON: {"items": [{"name": "Grilled Chicken", "grams": 150, "calories": 248}]}. '
            'If no food is visible, return {"items": []}.'
        : 'Bu fotoğraftaki tüm yiyecekleri tanı, tahmini gramaj ve kalorilerini (kcal) hesapla. '
            'Yalnızca şu formatta geçerli JSON döndür: {"items": [{"name": "Izgara Tavuk", "grams": 150, "calories": 248}]}. '
            'Eğer yiyecek görünmüyorsa {"items": []} döndür.';

    final raw = await _callGemini({
      'contents': [
        {
          'parts': [
            {'text': prompt},
            {
              'inline_data': {'mime_type': mime, 'data': base64Image},
            },
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.2,
        'responseMimeType': 'application/json',
      },
    });

    final decoded = jsonDecode(_extractJson(raw));
    final List list = decoded is Map && decoded['items'] is List
        ? decoded['items'] as List
        : (decoded is List ? decoded : []);

    return list.map<JsonMap>((item) {
      final m = JsonMap.from(item as Map);
      final g = ((m['grams'] as num?)?.toDouble() ?? 100).clamp(1, 5000).toDouble();
      final c = ((m['calories'] as num?)?.toInt() ?? 100).clamp(0, 5000).toInt();
      return {
        'name': (m['name'] ?? m['ad'] ?? 'Yiyecek').toString(),
        'grams': g,
        'calories': c,
        'kcalPerGram': g > 0 ? c / g : 1.0,
      };
    }).toList();
  }

  static Future<List<JsonMap>> suggestFridgeRecipes({
    required List<String> ingredients,
    required AppState state,
    String? mealType,
    int? maxCalories,
    int? maxPrepMinutes,
  }) async {
    final isEn = state.language == 'en';
    final diseases = state.diseases.isEmpty ? (isEn ? 'None' : 'Yok') : state.diseases.join(', ');
    final allergies = state.allergies.isEmpty ? (isEn ? 'None' : 'Yok') : state.allergies.join(', ');

    final filters = <String>[
      if (mealType != null && mealType.isNotEmpty)
        isEn ? 'Meal: $mealType' : 'Öğün: $mealType',
      if (maxCalories != null && maxCalories > 0)
        isEn ? 'Max kcal: $maxCalories' : 'Max kalori: $maxCalories',
      if (maxPrepMinutes != null && maxPrepMinutes > 0)
        isEn ? 'Max min: $maxPrepMinutes' : 'Max süre: $maxPrepMinutes dk',
    ];

    final prompt = isEn
        ? 'Suggest 3 healthy recipes using: ${ingredients.join(', ')}. '
            'Goal: ${state.goalSummaryText} (${state.dailyCalorieGoal} kcal/day). '
            'Eating habit: ${state.eatingHabit}. '
            'Diseases: $diseases | Allergies (STRICTLY AVOID): $allergies. '
            'Filters: ${filters.isEmpty ? 'None' : filters.join(', ')}. '
            'Return ONLY a JSON array: [{"ad": "Name", "kalori": 350, "sure": "15 min", "malzemeler": ["..."], "adimlar": ["..."]}]'
        : 'Elimdeki malzemelerle 3 sağlıklı tarif öner: ${ingredients.join(', ')}. '
            'Hedef: ${state.goalSummaryText} (Günlük ${state.dailyCalorieGoal} kcal). '
            'Yeme alışkanlığı: ${state.eatingHabit}. '
            'Hastalıklar: $diseases | Alerjiler (KESİNLİKLE KULLANMA): $allergies. '
            'Filtreler: ${filters.isEmpty ? 'Yok' : filters.join(', ')}. '
            'Yalnızca şu JSON dizisini döndür: [{"ad": "Tarif Adı", "kalori": 350, "sure": "15 dk", "malzemeler": ["..."], "adimlar": ["..."]}]';

    final raw = await _callGemini({
      'contents': [
        {
          'parts': [
            {'text': prompt},
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.5,
        'responseMimeType': 'application/json',
      },
    });

    final decoded = jsonDecode(_extractJson(raw));
    final List list = decoded is List
        ? decoded
        : (decoded is Map && decoded['recipes'] is List ? decoded['recipes'] as List : []);

    return list.map<JsonMap>((item) {
      final m = JsonMap.from(item as Map);
      return {
        'ad': (m['ad'] ?? m['name'] ?? 'Tarif').toString(),
        'kalori': ((m['kalori'] ?? m['calories'] ?? 300) as num).toInt(),
        'sure': (m['sure'] ?? m['time'] ?? '20 dk').toString(),
        'malzemeler': (m['malzemeler'] as List?)?.map((e) => e.toString()).toList() ?? <String>[],
        'adimlar': (m['adimlar'] as List?)?.map((e) => e.toString()).toList() ?? <String>[],
      };
    }).toList();
  }
}
