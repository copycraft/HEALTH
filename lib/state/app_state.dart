import 'dart:math';
import 'package:flutter/material.dart';
import '../models/food_item.dart';
import '../models/exercise_entry.dart';
import '../services/met_service.dart';

enum Sex { male, female }
enum ActivityLevel { sedentary, lightlyActive, moderatelyActive, veryActive, extraActive }
enum Goal { loss, maintain, gain }

class AppState extends ChangeNotifier {
  // Profile
  double weightKg = 75.0;
  double heightCm = 175.0;
  int age = 30;
  Sex sex = Sex.male;
  ActivityLevel activityLevel = ActivityLevel.lightlyActive;
  Goal goal = Goal.maintain;
  bool onboarded = false;

  // optional body measurements
  double waistCm = 0.0;
  double neckCm = 0.0;
  double hipCm = 0.0;

  // Meals & exercise
  final Map<String, List<Map<String, dynamic>>> meals = {
    'breakfast': [],
    'lunch': [],
    'dinner': [],
    'supper': [],
  };
  final List<ExerciseEntry> exerciseHistory = [];

  // Profile setters
  void setProfile({
    required double weightKg,
    required double heightCm,
    required int age,
    required Sex sex,
    required ActivityLevel activityLevel,
    required Goal goal,
    double? waistCm,
    double? neckCm,
    double? hipCm,
  }) {
    this.weightKg = weightKg;
    this.heightCm = heightCm;
    this.age = age;
    this.sex = sex;
    this.activityLevel = activityLevel;
    this.goal = goal;
    if (waistCm != null) this.waistCm = waistCm;
    if (neckCm != null) this.neckCm = neckCm;
    if (hipCm != null) this.hipCm = hipCm;
    onboarded = true;
    notifyListeners();
  }

  void setOnboarded(bool v) {
    onboarded = v;
    notifyListeners();
  }

  // Food methods (store item + grams)
  void addFood(String meal, FoodItem item, double grams) {
    final key = meal.toLowerCase();
    if (!meals.containsKey(key)) meals[key] = [];
    meals[key]!.add({'item': item, 'grams': grams});
    notifyListeners();
  }

  void removeFood(String meal, int index) {
    final key = meal.toLowerCase();
    if (!meals.containsKey(key)) return;
    final list = meals[key]!;
    if (index >= 0 && index < list.length) {
      list.removeAt(index);
      notifyListeners();
    }
  }

  double totalCaloriesForMeal(String meal) {
    final list = meals[meal.toLowerCase()] ?? [];
    double sum = 0;
    for (var rec in list) {
      final FoodItem item = rec['item'];
      final double grams = (rec['grams'] as num).toDouble();
      sum += (grams / 100.0) * item.kcalPer100g;
    }
    return sum;
  }

  double totalCaloriesToday() {
    double sum = 0;
    for (var key in meals.keys) sum += totalCaloriesForMeal(key);
    return sum;
  }

  // Exercise
  void addExercise(ExerciseEntry entry) {
    exerciseHistory.insert(0, entry);
    notifyListeners();
  }

  double totalExerciseCaloriesBurned() {
    double sum = 0;
    for (var e in exerciseHistory) {
      sum += MetService.calories(e.met, weightKg, e.minutes);
    }
    return sum;
  }

  // ---------------- METRICS ----------------
  double get heightM => heightCm / 100.0;
  double get bmi => heightM > 0 ? weightKg / (heightM * heightM) : 0;

  double get bmr {
    final base = 10 * weightKg + 6.25 * heightCm - 5 * age;
    return sex == Sex.male ? base + 5 : base - 161;
  }

  double get activityFactor {
    switch (activityLevel) {
      case ActivityLevel.sedentary:
        return 1.2;
      case ActivityLevel.lightlyActive:
        return 1.375;
      case ActivityLevel.moderatelyActive:
        return 1.55;
      case ActivityLevel.veryActive:
        return 1.725;
      case ActivityLevel.extraActive:
        return 1.9;
    }
  }

  double get tdee => bmr * activityFactor;

  double get bodyFatPercent {
    final s = sex == Sex.male ? 1.0 : 0.0;
    final bf = 1.2 * bmi + 0.23 * age - 10.8 * s - 5.4;
    return bf.clamp(2.0, 60.0);
  }

  double get bodyFatPercentNavy {
    try {
      if (waistCm <= 0 || neckCm <= 0) return double.nan;
      if (sex == Sex.male) {
        final a = 86.010 * log10(waistCm - neckCm);
        final b = 70.041 * log10(heightCm);
        return (a - b + 36.76);
      } else {
        if (hipCm <= 0) return double.nan;
        final a = 163.205 * log10(waistCm + hipCm - neckCm);
        final b = 97.684 * log10(heightCm);
        return (a - b - 78.387);
      }
    } catch (e) {
      return double.nan;
    }
  }

  double get idealWeightDevine {
    final inches = heightCm / 2.54;
    final baseInches = 60.0;
    if (sex == Sex.male) {
      return 50.0 + 2.3 * max(0.0, inches - baseInches);
    } else {
      return 45.5 + 2.3 * max(0.0, inches - baseInches);
    }
  }

  double get idealWeightBmi22 {
    final targetBmi = 22.5;
    return targetBmi * heightM * heightM;
  }

  double get ffmi {
    final bf = (bodyFatPercent.isFinite && !bodyFatPercent.isNaN) ? bodyFatPercent : bodyFatPercent;
    final leanKg = weightKg * max(0.0, (100.0 - bf) / 100.0);
    return leanKg / (heightM * heightM);
  }

  double get eer {
    final pa = (() {
      switch (activityLevel) {
        case ActivityLevel.sedentary:
          return 1.0;
        case ActivityLevel.lightlyActive:
          return 1.11;
        case ActivityLevel.moderatelyActive:
          return 1.25;
        case ActivityLevel.veryActive:
          return 1.48;
        case ActivityLevel.extraActive:
          return 1.56;
      }
    })();
    if (sex == Sex.male) {
      return 662 - (9.53 * age) + pa * (15.91 * weightKg + 539.6 * heightM);
    } else {
      return 354 - (6.91 * age) + pa * (9.36 * weightKg + 726 * heightM);
    }
  }

  Map<String, dynamic> macroRecommendation({double? kcal}) {
    final kcals = kcal ?? tdee;
    double pPct, fPct, cPct;
    switch (goal) {
      case Goal.loss:
        pPct = 0.35;
        fPct = 0.25;
        cPct = 0.40;
        break;
      case Goal.gain:
        pPct = 0.25;
        fPct = 0.25;
        cPct = 0.50;
        break;
      case Goal.maintain:
      default:
        pPct = 0.30;
        fPct = 0.30;
        cPct = 0.40;
    }
    final proteinKcal = kcals * pPct;
    final fatKcal = kcals * fPct;
    final carbKcal = kcals * cPct;
    final proteinG = proteinKcal / 4.0;
    final fatG = fatKcal / 9.0;
    final carbG = carbKcal / 4.0;
    return {
      'kcal': kcals,
      'protein_pct': pPct,
      'fat_pct': fPct,
      'carb_pct': cPct,
      'protein_g': proteinG,
      'fat_g': fatG,
      'carb_g': carbG,
    };
  }

  double log10(double x) => log(x) / ln10;
}
