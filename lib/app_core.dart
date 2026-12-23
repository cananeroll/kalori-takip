// ignore_for_file: deprecated_member_use
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef JsonMap = Map<String, dynamic>;
typedef StrMap = Map<String, String>;

class AppStrings {
  static const Map<String, StrMap> _values = {
    'tr': {
      'app_name': 'Kalori Takip',
      'login': 'Giriş Yap',
      'register': 'Kayıt Ol',
      'email': 'E-posta',
      'password': 'Şifre',
      'confirm_password': 'Şifre Tekrarı',
      'full_name': 'Ad Soyad',
      'forgot_password': 'Şifremi unuttum',
      'no_account': 'Hesabın yok mu? Kayıt ol',
      'have_account': 'Zaten hesabın var mı? Giriş yap',
      'terms_accept':
          'Kullanım koşullarını ve gizlilik politikasını okudum, anladım.',
      'hello': 'Merhaba',
      'home': 'Ana Sayfa',
      'camera': 'Kamera',
      'stats': 'İstatistik',
      'profile': 'Profil',
      'consumed': 'Alınan',
      'remaining': 'Kalan',
      'daily_goal': 'Günlük Hedef',
      'water_tracking': 'Su Takibi',
      'glasses': 'bardak',
      'add_food': 'Yemek Ekle',
      'breakfast': 'Kahvaltı',
      'lunch': 'Öğle',
      'dinner': 'Akşam',
      'snack': 'Ara Öğün',
      'recommendations': 'Öneriler',
      'fridge_recipe': 'Buzdolabı Tarifi',
      'notifications': 'Bildirimler',
      'settings': 'Profil ve Ayarlar',
      'edit_profile': 'Profil Bilgilerini Düzenle',
      'change_goal': 'Hedefi Değiştir',
      'theme': 'Tema',
      'light': 'Açık',
      'dark': 'Koyu',
      'language': 'Dil',
      'logout': 'Çıkış Yap',
      'medical_disclaimer':
          'Bu sayfadaki bilgiler yalnızca genel bilgilendirme amaçlıdır. Tıbbi tavsiye değildir.',
      'save': 'Kaydet',
      'cancel': 'İptal',
      'back': 'Geri',
      'next': 'İleri',
      'search_food': 'Besin ara (örn. yumurta, tavuk, pilav...)',
      'portion': 'Porsiyon',
      'gram': 'Gram',
      'take_photo': 'Fotoğraf Çek',
      'pick_gallery': 'Galeriden Seç',
      'add_to_meal': 'Öğüne Ekle',
      'save_favorite': 'Favorilere Kaydet',
      'saved_favorite': 'Favorilerde',
      'suggest_recipe': 'Tarif Öner',
      'weight_entry': 'Günlük Kilo Girişi (kg)',
      'weight_chart': 'Kilo Değişimi Grafiği',
      'weekly_calories': 'Haftalık Kalori Grafiği',
      'meal_reminder': 'Öğün Hatırlatıcısı',
      'water_reminder': 'Su İçme Hatırlatıcısı',
      'weigh_reminder': 'Tartılma Hatırlatıcısı',
      'favorites': 'Favori Tarifler',
      'no_meals_today': 'Henüz kayıt yok.',
    },
    'en': {
      'app_name': 'Calorie Tracker',
      'login': 'Log In',
      'register': 'Sign Up',
      'email': 'Email',
      'password': 'Password',
      'confirm_password': 'Confirm Password',
      'full_name': 'Full Name',
      'forgot_password': 'Forgot password',
      'no_account': "Don't have an account? Sign up",
      'have_account': 'Already have an account? Log in',
      'terms_accept': 'I have read and understood the terms and privacy policy.',
      'hello': 'Hello',
      'home': 'Home',
      'camera': 'Camera',
      'stats': 'Stats',
      'profile': 'Profile',
      'consumed': 'Consumed',
      'remaining': 'Remaining',
      'daily_goal': 'Daily Goal',
      'water_tracking': 'Water Tracker',
      'glasses': 'glasses',
      'add_food': 'Add Food',
      'breakfast': 'Breakfast',
      'lunch': 'Lunch',
      'dinner': 'Dinner',
      'snack': 'Snack',
      'recommendations': 'Recommendations',
      'fridge_recipe': 'Fridge Recipes',
      'notifications': 'Notifications',
      'settings': 'Profile & Settings',
      'edit_profile': 'Edit Profile Info',
      'change_goal': 'Change Goal',
      'theme': 'Theme',
      'light': 'Light',
      'dark': 'Dark',
      'language': 'Language',
      'logout': 'Log Out',
      'medical_disclaimer':
          'Information on this page is for general guidance only. It is not medical advice.',
      'save': 'Save',
      'cancel': 'Cancel',
      'back': 'Back',
      'next': 'Next',
      'search_food': 'Search food (e.g. egg, chicken, rice...)',
      'portion': 'Portion',
      'gram': 'Gram',
      'take_photo': 'Take Photo',
      'pick_gallery': 'Pick from Gallery',
      'add_to_meal': 'Add to Meal',
      'save_favorite': 'Save to Favorites',
      'saved_favorite': 'Favorited',
      'suggest_recipe': 'Suggest Recipes',
      'weight_entry': 'Daily Weight Entry (kg)',
      'weight_chart': 'Weight Progress Chart',
      'weekly_calories': 'Weekly Calorie Chart',
      'meal_reminder': 'Meal Reminder',
      'water_reminder': 'Water Reminder',
      'weigh_reminder': 'Weigh-in Reminder',
      'favorites': 'Favorite Recipes',
      'no_meals_today': 'No entries yet.',
    },
  };

  static String of(String lang, String key) =>
      _values[lang]?[key] ?? _values['tr']?[key] ?? key;

  static String mealLabel(String lang, String type) => of(lang, type);
}

class FoodItem {
  final String nameTr;
  final String nameEn;
  final double kcalPer100g;
  final double portionGrams;
  final String portionLabelTr;
  final String portionLabelEn;

  const FoodItem({
    required this.nameTr,
    required this.nameEn,
    required this.kcalPer100g,
    required this.portionGrams,
    required this.portionLabelTr,
    required this.portionLabelEn,
  });

  String displayName(String lang) => lang == 'en' ? nameEn : nameTr;
  String portionLabel(String lang) =>
      lang == 'en' ? portionLabelEn : portionLabelTr;
}

const List<FoodItem> kFoodDatabase = [
  FoodItem(nameTr: 'Haşlanmış Yumurta', nameEn: 'Boiled Egg', kcalPer100g: 155, portionGrams: 50, portionLabelTr: '1 adet (50g)', portionLabelEn: '1 egg (50g)'),
  FoodItem(nameTr: 'Menemen', nameEn: 'Menemen', kcalPer100g: 115, portionGrams: 200, portionLabelTr: '1 porsiyon (200g)', portionLabelEn: '1 serving (200g)'),
  FoodItem(nameTr: 'Beyaz Peynir', nameEn: 'White Cheese', kcalPer100g: 264, portionGrams: 30, portionLabelTr: '1 dilim (30g)', portionLabelEn: '1 slice (30g)'),
  FoodItem(nameTr: 'Kaşar Peyniri', nameEn: 'Cheddar Cheese', kcalPer100g: 353, portionGrams: 30, portionLabelTr: '1 dilim (30g)', portionLabelEn: '1 slice (30g)'),
  FoodItem(nameTr: 'Tam Buğday Ekmeği', nameEn: 'Whole Wheat Bread', kcalPer100g: 247, portionGrams: 30, portionLabelTr: '1 dilim (30g)', portionLabelEn: '1 slice (30g)'),
  FoodItem(nameTr: 'Simit', nameEn: 'Turkish Simit', kcalPer100g: 320, portionGrams: 100, portionLabelTr: '1 adet (100g)', portionLabelEn: '1 piece (100g)'),
  FoodItem(nameTr: 'Yulaf Ezmesi', nameEn: 'Oatmeal', kcalPer100g: 389, portionGrams: 40, portionLabelTr: '4 yemek kaşığı (40g)', portionLabelEn: '4 tbsp (40g)'),
  FoodItem(nameTr: 'Siyah Zeytin', nameEn: 'Black Olives', kcalPer100g: 115, portionGrams: 25, portionLabelTr: '5-6 adet (25g)', portionLabelEn: '5-6 pcs (25g)'),
  FoodItem(nameTr: 'Bal', nameEn: 'Honey', kcalPer100g: 304, portionGrams: 15, portionLabelTr: '1 yemek kaşığı (15g)', portionLabelEn: '1 tbsp (15g)'),
  FoodItem(nameTr: 'Izgara Tavuk Göğsü', nameEn: 'Grilled Chicken Breast', kcalPer100g: 165, portionGrams: 150, portionLabelTr: '1 porsiyon (150g)', portionLabelEn: '1 serving (150g)'),
  FoodItem(nameTr: 'Izgara Köfte', nameEn: 'Grilled Meatballs', kcalPer100g: 250, portionGrams: 150, portionLabelTr: '5 adet (150g)', portionLabelEn: '5 pcs (150g)'),
  FoodItem(nameTr: 'Izgara Somon', nameEn: 'Grilled Salmon', kcalPer100g: 208, portionGrams: 150, portionLabelTr: '1 fileto (150g)', portionLabelEn: '1 fillet (150g)'),
  FoodItem(nameTr: 'Ton Balığı (Suda)', nameEn: 'Tuna in Water', kcalPer100g: 116, portionGrams: 80, portionLabelTr: '1 kutu (80g)', portionLabelEn: '1 can (80g)'),
  FoodItem(nameTr: 'Mercimek Çorbası', nameEn: 'Lentil Soup', kcalPer100g: 68, portionGrams: 250, portionLabelTr: '1 kase (250g)', portionLabelEn: '1 bowl (250g)'),
  FoodItem(nameTr: 'Ezogelin Çorbası', nameEn: 'Ezogelin Soup', kcalPer100g: 75, portionGrams: 250, portionLabelTr: '1 kase (250g)', portionLabelEn: '1 bowl (250g)'),
  FoodItem(nameTr: 'Pirinç Pilavı', nameEn: 'Rice Pilaf', kcalPer100g: 165, portionGrams: 150, portionLabelTr: '1 porsiyon (150g)', portionLabelEn: '1 serving (150g)'),
  FoodItem(nameTr: 'Bulgur Pilavı', nameEn: 'Bulgur Pilaf', kcalPer100g: 120, portionGrams: 150, portionLabelTr: '1 porsiyon (150g)', portionLabelEn: '1 serving (150g)'),
  FoodItem(nameTr: 'Haşlanmış Makarna', nameEn: 'Boiled Pasta', kcalPer100g: 158, portionGrams: 160, portionLabelTr: '1 tabak (160g)', portionLabelEn: '1 plate (160g)'),
  FoodItem(nameTr: 'Kuru Fasulye', nameEn: 'White Bean Stew', kcalPer100g: 130, portionGrams: 220, portionLabelTr: '1 porsiyon (220g)', portionLabelEn: '1 serving (220g)'),
  FoodItem(nameTr: 'Nohut Yemeği', nameEn: 'Chickpea Stew', kcalPer100g: 145, portionGrams: 220, portionLabelTr: '1 porsiyon (220g)', portionLabelEn: '1 serving (220g)'),
  FoodItem(nameTr: 'Zeytinyağlı Taze Fasulye', nameEn: 'Green Beans in Olive Oil', kcalPer100g: 65, portionGrams: 200, portionLabelTr: '1 tabak (200g)', portionLabelEn: '1 plate (200g)'),
  FoodItem(nameTr: 'Karnıyarık', nameEn: 'Stuffed Eggplant', kcalPer100g: 145, portionGrams: 200, portionLabelTr: '1 adet (200g)', portionLabelEn: '1 piece (200g)'),
  FoodItem(nameTr: 'Lahmacun', nameEn: 'Lahmacun', kcalPer100g: 230, portionGrams: 130, portionLabelTr: '1 adet (130g)', portionLabelEn: '1 piece (130g)'),
  FoodItem(nameTr: 'Tavuk Döner Dürüm', nameEn: 'Chicken Doner Wrap', kcalPer100g: 215, portionGrams: 220, portionLabelTr: '1 dürüm (220g)', portionLabelEn: '1 wrap (220g)'),
  FoodItem(nameTr: 'Çoban Salata', nameEn: 'Shepherd Salad', kcalPer100g: 45, portionGrams: 200, portionLabelTr: '1 kase (200g)', portionLabelEn: '1 bowl (200g)'),
  FoodItem(nameTr: 'Yoğurt (Yarım Yağlı)', nameEn: 'Low-Fat Yogurt', kcalPer100g: 63, portionGrams: 150, portionLabelTr: '1 kase (150g)', portionLabelEn: '1 bowl (150g)'),
  FoodItem(nameTr: 'Ayran', nameEn: 'Ayran', kcalPer100g: 37, portionGrams: 200, portionLabelTr: '1 bardak (200ml)', portionLabelEn: '1 glass (200ml)'),
  FoodItem(nameTr: 'Süt (Yarım Yağlı)', nameEn: 'Low-Fat Milk', kcalPer100g: 47, portionGrams: 200, portionLabelTr: '1 bardak (200ml)', portionLabelEn: '1 glass (200ml)'),
  FoodItem(nameTr: 'Muz', nameEn: 'Banana', kcalPer100g: 89, portionGrams: 120, portionLabelTr: '1 orta boy (120g)', portionLabelEn: '1 medium (120g)'),
  FoodItem(nameTr: 'Elma', nameEn: 'Apple', kcalPer100g: 52, portionGrams: 150, portionLabelTr: '1 orta boy (150g)', portionLabelEn: '1 medium (150g)'),
  FoodItem(nameTr: 'Portakal', nameEn: 'Orange', kcalPer100g: 47, portionGrams: 160, portionLabelTr: '1 orta boy (160g)', portionLabelEn: '1 medium (160g)'),
  FoodItem(nameTr: 'Çiğ Badem', nameEn: 'Raw Almonds', kcalPer100g: 579, portionGrams: 25, portionLabelTr: '1 avuç (25g)', portionLabelEn: '1 handful (25g)'),
  FoodItem(nameTr: 'Ceviz İçi', nameEn: 'Walnuts', kcalPer100g: 654, portionGrams: 25, portionLabelTr: '4-5 tam (25g)', portionLabelEn: '4-5 pcs (25g)'),
  FoodItem(nameTr: 'Bitter Çikolata (%70)', nameEn: 'Dark Chocolate', kcalPer100g: 598, portionGrams: 20, portionLabelTr: '2 kare (20g)', portionLabelEn: '2 squares (20g)'),
  FoodItem(nameTr: 'Fıstık Ezmesi', nameEn: 'Peanut Butter', kcalPer100g: 588, portionGrams: 15, portionLabelTr: '1 yemek kaşığı (15g)', portionLabelEn: '1 tbsp (15g)'),
  FoodItem(nameTr: 'Türk Kahvesi (Şekersiz)', nameEn: 'Turkish Coffee', kcalPer100g: 5, portionGrams: 70, portionLabelTr: '1 fincan (70ml)', portionLabelEn: '1 cup (70ml)'),
  FoodItem(nameTr: 'Sütlü Latte', nameEn: 'Cafe Latte', kcalPer100g: 48, portionGrams: 250, portionLabelTr: '1 bardak (250ml)', portionLabelEn: '1 cup (250ml)'),
  FoodItem(nameTr: 'Patates Kızartması', nameEn: 'French Fries', kcalPer100g: 312, portionGrams: 120, portionLabelTr: '1 orta boy (120g)', portionLabelEn: '1 serving (120g)'),
  FoodItem(nameTr: 'Hamburger', nameEn: 'Hamburger', kcalPer100g: 265, portionGrams: 180, portionLabelTr: '1 adet (180g)', portionLabelEn: '1 burger (180g)'),
  FoodItem(nameTr: 'Pizza (Karışık)', nameEn: 'Mixed Pizza', kcalPer100g: 266, portionGrams: 110, portionLabelTr: '1 dilim (110g)', portionLabelEn: '1 slice (110g)'),
];

class AppState extends ChangeNotifier {
  static final AppState instance = AppState._internal();
  AppState._internal();

  bool isLoaded = false;

  List<String> registeredEmails = [];

  String userEmail = '';
  String userName = '';
  String userPassword = '';
  bool profileCompleted = false;

  int age = 20;
  String gender = 'female';
  double heightCm = 170;
  double weightKg = 62;
  double waistCm = 70;
  double hipCm = 95;
  double neckCm = 33;
  String activityLevel = 'moderate';
  String eatingHabit = 'Dengeli';
  List<String> diseases = [];
  List<String> allergies = [];

  double targetWeightKg = 58;
  int targetWeeks = 8;
  int dailyCalorieGoal = 1900;

  List<JsonMap> meals = [];
  Map<String, int> waterByDate = {};
  int dailyWaterGoal = 8;
  List<JsonMap> weightHistory = [];
  List<JsonMap> favoriteRecipes = [];

  bool isDarkMode = false;
  String language = 'tr';

  bool mealReminderEnabled = true;
  String mealReminderTime = '12:30';
  bool waterReminderEnabled = true;
  String waterReminderTime = '15:00';
  bool weighReminderEnabled = false;
  String weighReminderTime = '08:30';

  bool get isLoggedIn => userEmail.isNotEmpty;
  String get todayKey => formatDateKey(DateTime.now());

  String _norm(String email) => email.trim().toLowerCase();
  String _uKey(String key) => '${_norm(userEmail)}_$key';

  bool hasAccount(String email) => registeredEmails.contains(_norm(email));

  static String formatDateKey(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  double get bmi {
    final h = heightCm / 100.0;
    return h <= 0 ? 0 : weightKg / (h * h);
  }

  String get bmiCategory {
    final v = bmi;
    if (language == 'en') {
      if (v < 18.5) return 'Underweight';
      if (v < 25) return 'Normal';
      if (v < 30) return 'Overweight';
      return 'Obese';
    }
    if (v < 18.5) return 'Zayıf';
    if (v < 25) return 'Normal';
    if (v < 30) return 'Fazla Kilolu';
    return 'Obez';
  }

  double get maintenanceCalories {
    final bmr = gender == 'male'
        ? (10 * weightKg) + (6.25 * heightCm) - (5 * age) + 5
        : (10 * weightKg) + (6.25 * heightCm) - (5 * age) - 161;
    const f = {
      'sedentary': 1.2,
      'light': 1.375,
      'moderate': 1.55,
      'active': 1.725,
    };
    return bmr * (f[activityLevel] ?? 1.55);
  }

  int calculateRecommendedCalories({
    required double targetKg,
    required int weeks,
  }) {
    final days = (weeks <= 0 ? 1 : weeks) * 7;
    final delta = ((targetKg - weightKg) * 7700.0) / days;
    return (maintenanceCalories + delta).round().clamp(1200, 4000).toInt();
  }

  String get goalSummaryText {
    if ((targetWeightKg - weightKg).abs() < 0.5) {
      return language == 'en' ? 'Maintain weight' : 'Kiloyu korumak';
    }
    final w1 = weightKg.toStringAsFixed(1);
    final w2 = targetWeightKg.toStringAsFixed(1);
    if (targetWeightKg < weightKg) {
      return language == 'en'
          ? 'Lose weight ($w1 -> $w2 kg)'
          : 'Kilo vermek ($w1 -> $w2 kg)';
    }
    return language == 'en'
        ? 'Gain weight ($w1 -> $w2 kg)'
        : 'Kilo almak ($w1 -> $w2 kg)';
  }

  List<JsonMap> get todayMeals =>
      meals.where((m) => m['date'] == todayKey).toList();

  List<JsonMap> mealsForType(String t) =>
      todayMeals.where((m) => m['mealType'] == t).toList();

  int get todayCalories => todayMeals.fold<int>(
        0,
        (s, i) => s + ((i['calories'] as num?)?.toInt() ?? 0),
      );

  int get todayWater => waterByDate[todayKey] ?? 0;

  int get loggingStreakDays {
    int streak = 0;
    final now = DateTime.now();
    for (int i = 0; i < 30; i++) {
      final k = formatDateKey(now.subtract(Duration(days: i)));
      if (meals.any((m) => m['date'] == k)) {
        streak++;
      } else if (i > 0) {
        break;
      }
    }
    return streak;
  }

  List<JsonMap> get last7DaysCalories {
    final now = DateTime.now();
    const trD = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    const enD = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return List.generate(7, (idx) {
      final day = now.subtract(Duration(days: 6 - idx));
      final k = formatDateKey(day);
      final total = meals.where((m) => m['date'] == k).fold<int>(
            0,
            (s, i) => s + ((i['calories'] as num?)?.toInt() ?? 0),
          );
      return {
        'date': k,
        'label': language == 'en'
            ? enD[day.weekday - 1]
            : trD[day.weekday - 1],
        'calories': total,
      };
    });
  }

  void _resetUserFields() {
    userName = '';
    userPassword = '';
    profileCompleted = false;
    age = 20;
    gender = 'female';
    heightCm = 170;
    weightKg = 62;
    waistCm = 70;
    hipCm = 95;
    neckCm = 33;
    activityLevel = 'moderate';
    eatingHabit = 'Dengeli';
    diseases = [];
    allergies = [];
    targetWeightKg = 58;
    targetWeeks = 8;
    dailyCalorieGoal = 1900;
    meals = [];
    waterByDate = {};
    weightHistory = [];
    favoriteRecipes = [];
    mealReminderEnabled = true;
    mealReminderTime = '12:30';
    waterReminderEnabled = true;
    waterReminderTime = '15:00';
    weighReminderEnabled = false;
    weighReminderTime = '08:30';
  }

  void _loadUserData(SharedPreferences p) {
    _resetUserFields();
    userName = p.getString(_uKey('userName')) ?? '';
    userPassword = p.getString(_uKey('userPassword')) ?? '';
    profileCompleted = p.getBool(_uKey('profileCompleted')) ?? false;
    age = p.getInt(_uKey('age')) ?? 20;
    gender = p.getString(_uKey('gender')) ?? 'female';
    heightCm = p.getDouble(_uKey('heightCm')) ?? 170;
    weightKg = p.getDouble(_uKey('weightKg')) ?? 62;
    waistCm = p.getDouble(_uKey('waistCm')) ?? 70;
    hipCm = p.getDouble(_uKey('hipCm')) ?? 95;
    neckCm = p.getDouble(_uKey('neckCm')) ?? 33;
    activityLevel = p.getString(_uKey('activityLevel')) ?? 'moderate';
    eatingHabit = p.getString(_uKey('eatingHabit')) ?? 'Dengeli';
    diseases = p.getStringList(_uKey('diseases')) ?? [];
    allergies = p.getStringList(_uKey('allergies')) ?? [];
    targetWeightKg = p.getDouble(_uKey('targetWeightKg')) ?? 58;
    targetWeeks = p.getInt(_uKey('targetWeeks')) ?? 8;
    dailyCalorieGoal = p.getInt(_uKey('dailyCalorieGoal')) ?? 1900;
    mealReminderEnabled = p.getBool(_uKey('mealReminderEnabled')) ?? true;
    mealReminderTime = p.getString(_uKey('mealReminderTime')) ?? '12:30';
    waterReminderEnabled = p.getBool(_uKey('waterReminderEnabled')) ?? true;
    waterReminderTime = p.getString(_uKey('waterReminderTime')) ?? '15:00';
    weighReminderEnabled = p.getBool(_uKey('weighReminderEnabled')) ?? false;
    weighReminderTime = p.getString(_uKey('weighReminderTime')) ?? '08:30';

    final mStr = p.getString(_uKey('meals_v2'));
    if (mStr != null) {
      meals = (jsonDecode(mStr) as List)
          .map((e) => JsonMap.from(e as Map))
          .toList();
    }
    final wStr = p.getString(_uKey('waterByDate'));
    if (wStr != null) {
      waterByDate = (jsonDecode(wStr) as Map)
          .map((k, v) => MapEntry(k.toString(), (v as num).toInt()));
    }
    final whStr = p.getString(_uKey('weightHistory'));
    if (whStr != null) {
      weightHistory = (jsonDecode(whStr) as List)
          .map((e) => JsonMap.from(e as Map))
          .toList();
    }
    if (weightHistory.isEmpty && profileCompleted) {
      weightHistory.add({'date': todayKey, 'weight': weightKg});
    }
    final fStr = p.getString(_uKey('favoriteRecipes'));
    if (fStr != null) {
      favoriteRecipes = (jsonDecode(fStr) as List)
          .map((e) => JsonMap.from(e as Map))
          .toList();
    }
  }

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    isDarkMode = p.getBool('isDarkMode') ?? false;
    language = p.getString('language') ?? 'tr';
    registeredEmails = p.getStringList('registeredEmails') ?? [];
    userEmail = _norm(p.getString('userEmail') ?? '');

    if (userEmail.isNotEmpty) {
      _loadUserData(p);
    } else {
      _resetUserFields();
    }
    isLoaded = true;
    notifyListeners();
  }

  Future<void> saveAll() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('isDarkMode', isDarkMode);
    await p.setString('language', language);
    await p.setStringList('registeredEmails', registeredEmails);
    await p.setString('userEmail', _norm(userEmail));

    if (userEmail.isEmpty) return;

    await p.setString(_uKey('userName'), userName);
    await p.setString(_uKey('userPassword'), userPassword);
    await p.setBool(_uKey('profileCompleted'), profileCompleted);
    await p.setInt(_uKey('age'), age);
    await p.setString(_uKey('gender'), gender);
    await p.setDouble(_uKey('heightCm'), heightCm);
    await p.setDouble(_uKey('weightKg'), weightKg);
    await p.setDouble(_uKey('waistCm'), waistCm);
    await p.setDouble(_uKey('hipCm'), hipCm);
    await p.setDouble(_uKey('neckCm'), neckCm);
    await p.setString(_uKey('activityLevel'), activityLevel);
    await p.setString(_uKey('eatingHabit'), eatingHabit);
    await p.setStringList(_uKey('diseases'), diseases);
    await p.setStringList(_uKey('allergies'), allergies);
    await p.setDouble(_uKey('targetWeightKg'), targetWeightKg);
    await p.setInt(_uKey('targetWeeks'), targetWeeks);
    await p.setInt(_uKey('dailyCalorieGoal'), dailyCalorieGoal);
    await p.setBool(_uKey('mealReminderEnabled'), mealReminderEnabled);
    await p.setString(_uKey('mealReminderTime'), mealReminderTime);
    await p.setBool(_uKey('waterReminderEnabled'), waterReminderEnabled);
    await p.setString(_uKey('waterReminderTime'), waterReminderTime);
    await p.setBool(_uKey('weighReminderEnabled'), weighReminderEnabled);
    await p.setString(_uKey('weighReminderTime'), weighReminderTime);
    await p.setString(_uKey('meals_v2'), jsonEncode(meals));
    await p.setString(_uKey('waterByDate'), jsonEncode(waterByDate));
    await p.setString(_uKey('weightHistory'), jsonEncode(weightHistory));
    await p.setString(_uKey('favoriteRecipes'), jsonEncode(favoriteRecipes));
  }

  Future<void> login(String email, String password) async {
    final normalized = _norm(email);
    final p = await SharedPreferences.getInstance();
    userEmail = normalized;
    _loadUserData(p);
    if (!registeredEmails.contains(normalized)) {
      registeredEmails.add(normalized);
    }
    if (userName.isEmpty) userName = normalized.split('@').first;
    userPassword = password;
    await saveAll();
    notifyListeners();
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalized = _norm(email);
    if (registeredEmails.contains(normalized)) {
      return false;
    }
    userEmail = normalized;
    _resetUserFields();
    registeredEmails.add(normalized);
    userName = name;
    userPassword = password;
    profileCompleted = false;
    await saveAll();
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    userEmail = '';
    _resetUserFields();
    final p = await SharedPreferences.getInstance();
    await p.remove('userEmail');
    notifyListeners();
  }

  Future<void> updateProfile({
    required int newAge,
    required String newGender,
    required double newHeight,
    required double newWeight,
    required double newWaist,
    required double newHip,
    required double newNeck,
    required String newActivity,
    required String newEatingHabit,
    required List<String> newDiseases,
    required List<String> newAllergies,
  }) async {
    age = newAge;
    gender = newGender;
    heightCm = newHeight;
    weightKg = newWeight;
    waistCm = newWaist;
    hipCm = newHip;
    neckCm = newNeck;
    activityLevel = newActivity;
    eatingHabit = newEatingHabit;
    diseases = List<String>.from(newDiseases);
    allergies = List<String>.from(newAllergies);
    profileCompleted = true;
    _upsertWeightLog(todayKey, newWeight);
    dailyCalorieGoal = calculateRecommendedCalories(
      targetKg: targetWeightKg,
      weeks: targetWeeks,
    );
    await saveAll();
    notifyListeners();
  }

  Future<void> updateGoal({
    required double newTargetWeight,
    required int newTargetWeeks,
  }) async {
    targetWeightKg = newTargetWeight;
    targetWeeks = newTargetWeeks;
    dailyCalorieGoal = calculateRecommendedCalories(
      targetKg: newTargetWeight,
      weeks: newTargetWeeks,
    );
    await saveAll();
    notifyListeners();
  }

  Future<void> addMeal({
    required String name,
    required int calories,
    required String mealType,
    double? grams,
    String? imagePath,
  }) async {
    meals.add({
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'name': name,
      'calories': calories,
      'grams': grams ?? 0,
      'mealType': mealType,
      'date': todayKey,
      'imagePath': imagePath,
    });
    await saveAll();
    notifyListeners();
  }

  Future<void> deleteMealById(String id) async {
    meals.removeWhere((m) => m['id'] == id);
    await saveAll();
    notifyListeners();
  }

  Future<void> changeWater(int delta) async {
    waterByDate[todayKey] =
        ((waterByDate[todayKey] ?? 0) + delta).clamp(0, 30).toInt();
    await saveAll();
    notifyListeners();
  }

  void _upsertWeightLog(String dateKey, double w) {
    final idx = weightHistory.indexWhere((e) => e['date'] == dateKey);
    if (idx >= 0) {
      weightHistory[idx]['weight'] = w;
    } else {
      weightHistory.add({'date': dateKey, 'weight': w});
      weightHistory.sort(
        (a, b) => (a['date'] as String).compareTo(b['date'] as String),
      );
    }
  }

  Future<void> addWeightEntry(double w) async {
    weightKg = w;
    _upsertWeightLog(todayKey, w);
    await saveAll();
    notifyListeners();
  }

  bool isRecipeFavorite(String name) =>
      favoriteRecipes.any((r) => r['ad'] == name);

  Future<void> toggleFavoriteRecipe(JsonMap recipe) async {
    final name = recipe['ad']?.toString() ?? '';
    final idx = favoriteRecipes.indexWhere((r) => r['ad'] == name);
    if (idx >= 0) {
      favoriteRecipes.removeAt(idx);
    } else {
      favoriteRecipes.add(JsonMap.from(recipe));
    }
    await saveAll();
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    isDarkMode = value;
    await saveAll();
    notifyListeners();
  }

  Future<void> setLanguage(String lang) async {
    language = lang;
    await saveAll();
    notifyListeners();
  }

  Future<void> updateReminders({
    required bool mealEnabled,
    required String mealTime,
    required bool waterEnabled,
    required String waterTime,
    required bool weighEnabled,
    required String weighTime,
  }) async {
    mealReminderEnabled = mealEnabled;
    mealReminderTime = mealTime;
    waterReminderEnabled = waterEnabled;
    waterReminderTime = waterTime;
    weighReminderEnabled = weighEnabled;
    weighReminderTime = weighTime;
    await saveAll();
    notifyListeners();
  }
}