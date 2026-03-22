import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/theme.dart';
import 'providers/recipe_provider.dart';
import 'ui/screens/main_layout.dart';
import 'data/models/ingredient.dart';
import 'data/models/recipe.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicialización de Hive Local-First
  await Hive.initFlutter();
  Hive.registerAdapter(IngredientAdapter());
  Hive.registerAdapter(RecipeAdapter());
  
  final alacenaBox = await Hive.openBox<Ingredient>('alacena_box');
  final recetasBox = await Hive.openBox<Recipe>('recipes_box');
  
  // Pre-carga Puebla Context Expandido (Demo)
  if (alacenaBox.isEmpty) {
    await alacenaBox.addAll([
      Ingredient(id: 'a1', name: 'Harina de Trigo', cost: 25.0, unit: 'kg'),
      Ingredient(id: 'a2', name: 'Huevo', cost: 40.0, unit: '12 piezas'),
      Ingredient(id: 'a3', name: 'Azúcar', cost: 32.0, unit: 'kg'),
      Ingredient(id: 'a4', name: 'Leche', cost: 28.0, unit: 'litro'),
      Ingredient(id: 'a5', name: 'Mantequilla', cost: 95.0, unit: 'kg'),
      Ingredient(id: 'a6', name: 'Carne Molida', cost: 180.0, unit: 'kg'),
      Ingredient(id: 'a7', name: 'Tortillas', cost: 22.0, unit: 'kg'),
      Ingredient(id: 'a8', name: 'Cacao en Polvo', cost: 140.0, unit: 'kg'),
      Ingredient(id: 'a9', name: 'Moras Frescas', cost: 85.0, unit: 'kg'),
    ]);
  }

  if (recetasBox.isEmpty) {
    await recetasBox.addAll([
      Recipe(
        id: 'r_pastel_demo',
        name: 'Pastel de Moras',
        iconName: 'bakery_dining',
        desiredMargin: 40.0,
        totalPortions: 10,
        ingredients: [
          Ingredient(id: 'a1', name: 'Harina de Trigo', cost: 25.0, quantity: 1.5, unit: 'kg'),
          Ingredient(id: 'a5', name: 'Mantequilla', cost: 95.0, quantity: 0.5, unit: 'kg'),
          Ingredient(id: 'a9', name: 'Moras Frescas', cost: 85.0, quantity: 0.8, unit: 'kg'),
        ],
      ),
      Recipe(
        id: 'r_brownie_demo',
        name: 'Brownie Clásico',
        iconName: 'cake',
        desiredMargin: 50.0,
        totalPortions: 12,
        ingredients: [
          Ingredient(id: 'a1', name: 'Harina de Trigo', cost: 25.0, quantity: 0.8, unit: 'kg'),
          Ingredient(id: 'a2', name: 'Huevo', cost: 40.0, quantity: 0.5, unit: '12 piezas'),
          Ingredient(id: 'a3', name: 'Azúcar', cost: 32.0, quantity: 0.5, unit: 'kg'),
          Ingredient(id: 'a5', name: 'Mantequilla', cost: 95.0, quantity: 0.2, unit: 'kg'),
          Ingredient(id: 'a8', name: 'Cacao en Polvo', cost: 140.0, quantity: 0.3, unit: 'kg'),
        ],
      ),
      Recipe(
        id: 'r_tacos_demo',
        name: 'Tacos de Carne Molida',
        iconName: 'dinner_dining', // Icono para tacos referenciado
        desiredMargin: 45.0,
        totalPortions: 5,
        hiddenCosts: 15.0, // Gas
        ingredients: [
          Ingredient(id: 'a6', name: 'Carne Molida', cost: 180.0, quantity: 1.0, unit: 'kg'),
          Ingredient(id: 'a7', name: 'Tortillas', cost: 22.0, quantity: 1.0, unit: 'kg'),
        ],
      ),
    ]);
  }

  runApp(const CostoRealApp());
}

class CostoRealApp extends StatelessWidget {
  const CostoRealApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RecipeProvider()),
      ],
      child: MaterialApp(
        title: 'Costo Real PWA - Puebla',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const MainLayout(),
      ),
    );
  }
}
