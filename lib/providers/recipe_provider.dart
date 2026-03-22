import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../data/models/ingredient.dart';
import '../data/models/recipe.dart';

class RecipeProvider extends ChangeNotifier {
  Recipe _currentRecipe = Recipe(
    id: '1',
    name: 'Nueva Receta',
    hiddenCosts: 0.0, 
    desiredMargin: 30.0,
    totalPortions: 1, // Nuevo: Soporte para porciones
  );

  // Configuraciones de costo base de Puebla (MXN)
  final double _costoGasBase = 15.0;
  final double _costoEmpaqueBase = 8.5;

  // Estado de Navegación del Creador
  bool _isCreating = false;
  bool _isEditingExisting = false;

  Recipe? _selectedRecipe;

  // Estado temporal de los toggles de Gastos
  bool _useGas = false;
  bool _useEmpaque = false;

  Recipe get currentRecipe => _currentRecipe;
  Recipe? get selectedRecipe => _selectedRecipe;
  bool get useGas => _useGas;
  bool get useEmpaque => _useEmpaque;
  bool get isCreating => _isCreating;
  
  List<Recipe> get savedRecipes {
    return Hive.box<Recipe>('recipes_box').values.toList();
  }

  // Lista de ingredientes disponibles en alacena
  List<Ingredient> get alacena {
    final box = Hive.box<Ingredient>('alacena_box');
    return box.values.toList();
  }

  void _recalculate() {
    double calcHiddenCosts = 0.0;
    if (_useGas) calcHiddenCosts += _costoGasBase;
    if (_useEmpaque) calcHiddenCosts += _costoEmpaqueBase;

    _currentRecipe = Recipe(
      id: _currentRecipe.id,
      name: _currentRecipe.name,
      ingredients: _currentRecipe.ingredients,
      hiddenCosts: calcHiddenCosts,
      desiredMargin: _currentRecipe.desiredMargin,
      totalPortions: _currentRecipe.totalPortions,
    );
  }

  void toggleGas(bool val) {
    _useGas = val;
    _recalculate();
    notifyListeners();
  }

  void toggleEmpaque(bool val) {
    _useEmpaque = val;
    _recalculate();
    notifyListeners();
  }

  void startCreating() {
    _isCreating = true;
    _isEditingExisting = false;
    _useGas = false;
    _useEmpaque = false;
    _currentRecipe = Recipe(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'Nueva Receta',
      hiddenCosts: 0.0,
      desiredMargin: 30.0, // Reseteo
      totalPortions: 1,
    );
    notifyListeners();
  }

  void editRecipe(Recipe recipe) {
    _isCreating = true;
    _isEditingExisting = true;
    _currentRecipe = recipe;
    
    // Restaurar toggles aproximados
    _useGas = false;
    _useEmpaque = false;
    if (recipe.hiddenCosts == _costoGasBase) {
      _useGas = true;
    } else if (recipe.hiddenCosts == _costoEmpaqueBase) {
      _useEmpaque = true;
    } else if (recipe.hiddenCosts >= _costoGasBase + _costoEmpaqueBase) {
      _useGas = true;
      _useEmpaque = true;
    }
    notifyListeners();
  }

  void selectRecipe(Recipe recipe) {
    _selectedRecipe = recipe;
    notifyListeners();
  }

  void deleteRecipe(String id) {
    final box = Hive.box<Recipe>('recipes_box');
    // Buscamos la llave asociada a este ID en Hive
    final key = box.keys.firstWhere((k) => box.get(k)?.id == id, orElse: () => null);
    if (key != null) {
      box.delete(key);
    }
    
    if (_selectedRecipe?.id == id) {
      _selectedRecipe = null;
    }
    notifyListeners();
  }

  void saveCurrentRecipe() {
    final box = Hive.box<Recipe>('recipes_box');
    
    if (_isEditingExisting) {
       final key = box.keys.firstWhere((k) => box.get(k)?.id == _currentRecipe.id, orElse: () => null);
       if (key != null) {
         box.put(key, _currentRecipe);
       }
    } else {
       box.add(_currentRecipe);
    }
    
    _selectedRecipe = _currentRecipe; // Auto-seleccionar al guardar
    _isCreating = false;
    _isEditingExisting = false;
    notifyListeners();
  }

  void cancelCreating() {
    _isCreating = false;
    _isEditingExisting = false;
    notifyListeners();
  }

  void updateSelectedDesiredMargin(double marginPercentage) {
    if (_selectedRecipe == null) return;
    _selectedRecipe = Recipe(
      id: _selectedRecipe!.id,
      name: _selectedRecipe!.name,
      ingredients: _selectedRecipe!.ingredients,
      hiddenCosts: _selectedRecipe!.hiddenCosts,
      desiredMargin: marginPercentage,
      totalPortions: _selectedRecipe!.totalPortions,
      iconName: _selectedRecipe!.iconName,
    );
    // Sincronizar persistencia
    final box = Hive.box<Recipe>('recipes_box');
    final key = box.keys.firstWhere((k) => box.get(k)?.id == _selectedRecipe!.id, orElse: () => null);
    if (key != null) {
      box.put(key, _selectedRecipe!);
    }
    notifyListeners();
  }

  void updateDesiredMargin(double marginPercentage) {
    _currentRecipe = Recipe(
      id: _currentRecipe.id,
      name: _currentRecipe.name,
      ingredients: _currentRecipe.ingredients,
      hiddenCosts: _currentRecipe.hiddenCosts,
      desiredMargin: marginPercentage,
      totalPortions: _currentRecipe.totalPortions,
      iconName: _currentRecipe.iconName,
    );
    notifyListeners();
  }

  void updateTotalPortions(int portions) {
    if (portions < 1) portions = 1;
    _currentRecipe = Recipe(
        id: _currentRecipe.id,
        name: _currentRecipe.name,
        ingredients: _currentRecipe.ingredients,
        hiddenCosts: _currentRecipe.hiddenCosts,
        desiredMargin: _currentRecipe.desiredMargin,
        totalPortions: portions,
        iconName: _currentRecipe.iconName,
    );
    notifyListeners();
  }

  void updateRecipeName(String name) {
    _currentRecipe = Recipe(
        id: _currentRecipe.id,
        name: name.isEmpty ? 'Nueva Receta' : name,
        ingredients: _currentRecipe.ingredients,
        hiddenCosts: _currentRecipe.hiddenCosts,
        desiredMargin: _currentRecipe.desiredMargin,
        totalPortions: _currentRecipe.totalPortions,
        iconName: _currentRecipe.iconName,
    );
    notifyListeners();
  }

  void addIngredientFromAlacena(Ingredient baseIngredient, double amountToUse) {
    
    // Aquí el ID no se cambia para vincular la receta con Hive
    // Con 'copyWith' copiamos la referencia original pero sobreescribimos la cantidad usada.
    final usedIngredient = baseIngredient.copyWith(
      quantity: amountToUse,
    );

    final updated = List<Ingredient>.from(_currentRecipe.ingredients)
        ..removeWhere((i) => i.id == baseIngredient.id) // Evita duplicados, si hay, lo reemplaza
        ..add(usedIngredient);
    
    _currentRecipe = Recipe(
      id: _currentRecipe.id,
      name: _currentRecipe.name,
      ingredients: updated,
      hiddenCosts: _currentRecipe.hiddenCosts,
      desiredMargin: _currentRecipe.desiredMargin,
      totalPortions: _currentRecipe.totalPortions,
      iconName: _currentRecipe.iconName,
    );
    notifyListeners();
  }

  void removeIngredient(String recipeIngredientId) {
    final updated = _currentRecipe.ingredients.where((i) => i.id != recipeIngredientId).toList();
    _currentRecipe = Recipe(
      id: _currentRecipe.id,
      name: _currentRecipe.name,
      ingredients: updated,
      hiddenCosts: _currentRecipe.hiddenCosts,
      desiredMargin: _currentRecipe.desiredMargin,
      totalPortions: _currentRecipe.totalPortions,
      iconName: _currentRecipe.iconName,
    );
    notifyListeners();
  }
}
