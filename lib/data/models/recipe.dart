import 'package:hive/hive.dart';
import 'ingredient.dart';

part 'recipe.g.dart';

@HiveType(typeId: 1)
class Recipe {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final List<Ingredient> ingredients; 
  @HiveField(3)
  final double hiddenCosts;
  @HiveField(4)
  final double desiredMargin; 
  @HiveField(5)
  final int totalPortions; 
  @HiveField(6)
  final String iconName; // Para los visuales: 'bakery_dining', etc.

  Recipe({
    required this.id,
    required this.name,
    this.ingredients = const [],
    this.hiddenCosts = 0.0,
    this.desiredMargin = 30.0,
    this.totalPortions = 1,
    this.iconName = 'restaurant',
  });

  // Costo de Insumos reaccionando a la Alacena (Hive)
  double getIngredientsCost(List<Ingredient> alacena) {
    double total = 0.0;
    for (var recipeIng in ingredients) {
      // Busca el precio base actualizado en la alacena vinculada por ID
      final baseIng = alacena.cast<Ingredient?>().firstWhere(
        (a) => a?.id == recipeIng.id,
        orElse: () => null,
      );
      
      // Si existe, usa el costo base actual multiplicado por la cantidad en la receta
      if (baseIng != null) {
        total += baseIng.cost * recipeIng.quantity;
      } else {
        // Fallback si eliminaron el ingrediente de la alacena
        total += recipeIng.cost * recipeIng.quantity;
      }
    }
    return total;
  }
  // Costo Operativo (Producción) con 3% de Mermas añadidas de facto
  double getProductionCost(List<Ingredient> alacena) => getIngredientsCost(alacena) * 1.03;

  double getTotalCost(List<Ingredient> alacena) => getProductionCost(alacena) + hiddenCosts;

  double getSalesPrice(List<Ingredient> alacena) {
    if (desiredMargin >= 100) return 0.0;
    return getTotalCost(alacena) / (1 - (desiredMargin / 100));
  }

  double getSalesPricePerPortion(List<Ingredient> alacena) {
    return getSalesPrice(alacena) / (totalPortions > 0 ? totalPortions : 1);
  }
}
