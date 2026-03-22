import 'package:hive/hive.dart';

part 'ingredient.g.dart';

@HiveType(typeId: 0)
class Ingredient {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final double cost; // Costo por unidad base
  @HiveField(3)
  final double quantity; // Cantidad a usar
  @HiveField(4)
  final String unit; // Ejemplo: 'kg', '12 piezas'

  Ingredient({
    required this.id,
    required this.name,
    required this.cost,
    this.quantity = 1.0,
    this.unit = 'kg',
  });

  double get totalCost => cost * quantity;

  // Método helper para crear una copia (útil para Recipe)
  Ingredient copyWith({String? id, String? name, double? cost, double? quantity, String? unit}) {
    return Ingredient(
      id: id ?? this.id,
      name: name ?? this.name,
      cost: cost ?? this.cost,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
    );
  }
}
