class FoodItem {
  final String id;
  final String name;
  final double kcalPer100g;
  final String? notes;

  FoodItem({required this.id, required this.name, required this.kcalPer100g, this.notes});
}
