import '../models/food_item.dart';

class FoodService {
  static final List<FoodItem> sample = [
    FoodItem(id: 'bacon', name: 'Fried bacon', kcalPer100g: 540.0),
    FoodItem(id: 'eggs', name: 'Scrambled eggs', kcalPer100g: 154.0),
    FoodItem(id: 'apple', name: 'Apple', kcalPer100g: 52.0),
  ];

  static List<FoodItem> search(String q) {
    final low = q.toLowerCase();
    return sample.where((s) => s.name.toLowerCase().contains(low)).toList();
  }
}
