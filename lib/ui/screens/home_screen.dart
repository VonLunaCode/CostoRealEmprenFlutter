import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/recipe_provider.dart';
import '../../data/models/ingredient.dart';
import '../../core/theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecipeProvider>();
    final isCreating = provider.isCreating;

    if (isCreating) {
      return const _CreatorWizard();
    } else {
      return _buildRecipeList(context, provider);
    }
  }

  Widget _buildRecipeList(BuildContext context, RecipeProvider provider) {
    if (provider.savedRecipes.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Mis Recetas', style: TextStyle(fontWeight: FontWeight.bold))),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.receipt_long, size: 80, color: AppTheme.grayInactive),
              const SizedBox(height: 24),
              const Text('Aún no tienes recetas.', style: TextStyle(fontSize: 18, color: AppTheme.grayInactive)),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: () => provider.startCreating(),
                icon: const Icon(Icons.add),
                label: const Text('Crear mi primera Receta', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      );
    }

    final currencyFormatter = NumberFormat.currency(symbol: 'MXN\$ ', decimalDigits: 2);
    final alacena = provider.alacena;

    return Scaffold(
      appBar: AppBar(title: const Text('Mis Recetas', style: TextStyle(fontWeight: FontWeight.bold))),
      body: ListView.separated(
        padding: const EdgeInsets.all(24),
        itemCount: provider.savedRecipes.length,
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final r = provider.savedRecipes[index];
          // Validar el precio actual contra la alacena
          return Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: AppTheme.grayInactive.withValues(alpha: 0.2)),
            ),
            color: Colors.white,
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(backgroundColor: AppTheme.greenProfit, child: Icon(_getIconData(r.iconName), color: Colors.white)),
              title: Text(r.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              subtitle: Text('${r.ingredients.length} insumos | ${r.totalPortions} ${r.totalPortions == 1 ? "Porción" : "Porciones"}'),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                   const Text('Sugerido', style: TextStyle(fontSize: 12, color: AppTheme.grayInactive, fontWeight: FontWeight.bold)),
                   Text(
                    currencyFormatter.format(r.getSalesPricePerPortion(alacena)), 
                  style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.greenProfit, fontSize: 16)
                ),
              ],
            ),
            onTap: () => _showRecipeDetails(context, r, provider, currencyFormatter, alacena),
          ),
        );
      },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => provider.startCreating(),
        backgroundColor: AppTheme.greenProfit,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Nueva', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  IconData _getIconData(String name) {
    switch (name) {
      case 'bakery_dining':
        return Icons.bakery_dining;
      case 'cake':
        return Icons.cake;
      case 'dinner_dining':
        return Icons.dinner_dining;
      case 'fastfood':
        return Icons.fastfood;
      case 'local_pizza':
        return Icons.local_pizza;
      case 'soup_kitchen':
        return Icons.soup_kitchen;
      default:
        return Icons.restaurant;
    }
  }

  void _showRecipeDetails(BuildContext context, dynamic recipe, RecipeProvider provider, NumberFormat formatter, dynamic alacena) {
    provider.selectRecipe(recipe); // Selecciona para Rentabilidad
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(recipe.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('${recipe.totalPortions} porciones | ${recipe.ingredients.length} insumos', style: const TextStyle(color: AppTheme.grayInactive)),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        provider.editRecipe(recipe);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: AppTheme.greenProfit),
                        foregroundColor: AppTheme.greenProfit,
                      ),
                      icon: const Icon(Icons.edit),
                      label: const Text('Editar Receta'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _confirmDelete(context, recipe, provider);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: AppTheme.redAlert),
                        foregroundColor: AppTheme.redAlert,
                      ),
                      icon: const Icon(Icons.delete),
                      label: const Text('Eliminar'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    // Opcional: Podría navegar al tab de Rentabilidad programáticamente si se tuviera GlobalKey.
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Revisa la pestaña de Rentabilidad')));
                  },
                  icon: const Icon(Icons.pie_chart),
                  label: const Text('Ver Veredicto Financiero'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, dynamic recipe, RecipeProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('¿Eliminar receta?'),
        content: Text('Se borrará permanentemente "${recipe.name}".'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.redAlert),
            onPressed: () {
              provider.deleteRecipe(recipe.id);
              Navigator.pop(context);
            },
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------
// Componente Wizard de Creación de Receta
// -------------------------------------------------------------
class _CreatorWizard extends StatefulWidget {
  const _CreatorWizard();

  @override
  State<_CreatorWizard> createState() => _CreatorWizardState();
}

class _CreatorWizardState extends State<_CreatorWizard> {
  int _currentStep = 0;
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecipeProvider>();
    final recipe = provider.currentRecipe;
    final alacena = provider.alacena;
    final currencyFormatter = NumberFormat.currency(symbol: 'MXN\$ ', decimalDigits: 2);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => provider.cancelCreating(),
        ),
        title: const Text('Creador de Recetas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      body: Stepper(
        type: StepperType.horizontal,
        currentStep: _currentStep,
        elevation: 0,
        controlsBuilder: (context, details) {
           final isLastStep = _currentStep == 2;
           final bool isStep1Valid = recipe.ingredients.isNotEmpty;

           return Padding(
             padding: const EdgeInsets.only(top: 24.0),
             child: Row(
               children: [
                 if (!isLastStep)
                   Expanded(
                     child: FilledButton(
                       onPressed: (_currentStep == 0 && !isStep1Valid) ? null : details.onStepContinue,
                       child: const Text('Continuar'),
                     ),
                   ),
                 if (isLastStep)
                   Expanded(
                     child: FilledButton.icon(
                       onPressed: () {
                          if(_nameController.text.isNotEmpty) {
                             provider.updateRecipeName(_nameController.text);
                          }
                          provider.saveCurrentRecipe();
                       },
                       icon: const Icon(Icons.save),
                       label: const Text('Guardar Receta Profesional'),
                     ),
                   ),
                 const SizedBox(width: 12),
                 if (_currentStep > 0)
                   Expanded(
                     child: TextButton(
                       onPressed: details.onStepCancel,
                       child: const Text('Atrás'),
                     ),
                   ),
               ],
             ),
           );
        },
        onStepTapped: (index) {
          // Habilitar tap libre, solo bloqueamos avance agresivo si está vacío y no quiere oprimir 'Continuar'
          if (index == 1 && recipe.ingredients.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Agrega al menos un ingrediente')));
            return;
          }
           setState(() => _currentStep = index);
        },
        onStepContinue: () {
          if (_currentStep < 2) {
            setState(() => _currentStep += 1);
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) {
            setState(() => _currentStep -= 1);
          }
        },
        steps: [
          // PASO 1: Insumos y Porciones
          Step(
            isActive: _currentStep >= 0,
            title: const Text('Insumos'),
            content: _buildStep1Insumos(provider, recipe, alacena, currencyFormatter),
          ),
          // PASO 2: Gastos Invisibles
          Step(
            isActive: _currentStep >= 1,
            title: const Text('Gastos'),
            content: _buildStep2Gastos(provider),
          ),
          // PASO 3: Veredicto
          Step(
            isActive: _currentStep >= 2,
            title: const Text('Veredicto'),
            content: _buildStep3Veredicto(provider, recipe, alacena, currencyFormatter),
          ),
        ],
      ),
    );
  }

  Widget _buildStep1Insumos(RecipeProvider provider, dynamic recipe, List<Ingredient> alacena, NumberFormat formatter) {
     return Column(
       crossAxisAlignment: CrossAxisAlignment.start,
       children: [
         TextField(
           controller: _nameController,
           decoration: const InputDecoration(
             labelText: 'Nombre de la Receta',
             hintText: 'Ej. Pastel de Zanahoria',
             border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
             prefixIcon: Icon(Icons.fastfood),
           ),
           onChanged: (val) => provider.updateRecipeName(val),
         ),
         const SizedBox(height: 24),
         Row(
           children: [
             Expanded(
               child: TextFormField(
                 initialValue: recipe.totalPortions.toString(),
                 keyboardType: TextInputType.number,
                 decoration: const InputDecoration(
                    labelText: 'Porciones Totales (Mínimo 1)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
                    prefixIcon: Icon(Icons.people),
                 ),
                 onChanged: (val) {
                   final portions = int.tryParse(val);
                   if (portions != null && portions > 0) {
                     provider.updateTotalPortions(portions);
                   }
                 },
               ),
             ),
           ],
         ),
         const SizedBox(height: 32),
         Row(
           mainAxisAlignment: MainAxisAlignment.spaceBetween,
           children: [
             const Text('Requisición de Insumos', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
             FilledButton.icon(
               onPressed: () async {
                 final selected = await showSearch<Ingredient?>(
                   context: context,
                   delegate: IngredientSearchDelegate(alacena),
                 );
                 if (selected != null && mounted) {
                   _pedirCantidad(context, selected, provider);
                 }
               },
               style: FilledButton.styleFrom(
                 backgroundColor: AppTheme.greenProfit.withValues(alpha: 0.1),
                 foregroundColor: AppTheme.greenProfit,
                 elevation: 0,
                 padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
               ),
               icon: const Icon(Icons.add),
               label: const Text('Añadir'),
             ),
           ],
         ),
         const SizedBox(height: 16),
         recipe.ingredients.isEmpty ? 
          Container(
             width: double.infinity,
             padding: const EdgeInsets.symmetric(vertical: 40),
             decoration: BoxDecoration(color: AppTheme.grayInactive.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(16)),
             child: const Text('Requisición vacía.*', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
          )
         : ListView.separated(
             shrinkWrap: true,
             physics: const NeverScrollableScrollPhysics(),
             itemCount: recipe.ingredients.length,
             separatorBuilder: (context, index) => const SizedBox(height: 8),
             itemBuilder: (context, index) {
               final ing = recipe.ingredients[index];
               final imageUrl = 'https://placehold.co/100x100/4CAF50/FFFFFF/png?text=${Uri.encodeComponent(ing.name)}';
               // Recalcular dinamico a hive
               final baseCost = alacena.firstWhere((a) => a.id == ing.id, orElse: () => ing).cost;

               return ListTile(
                 contentPadding: EdgeInsets.zero,
                 leading: ClipRRect(
                   borderRadius: BorderRadius.circular(10),
                   child: Image.network(imageUrl, width: 44, height: 44, fit: BoxFit.cover),
                 ),
                 title: Text(ing.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                 subtitle: Text('${ing.quantity.toStringAsFixed(2)} x ${formatter.format(baseCost)} (por ${ing.unit})'),
                 trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: AppTheme.redAlert),
                    onPressed: () => provider.removeIngredient(ing.id),
                 ),
               );
             },
         )
       ],
     );
  }

  Widget _buildStep2Gastos(RecipeProvider provider) {
     return Column(
       crossAxisAlignment: CrossAxisAlignment.start,
       children: [
          const Text('Gastos Operativos (Fijos)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Todo negocio tiene gastos no visibles por unidad. Habilita los que correspondan para cargar la porción justa del coste global de la cocina.', style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 24),
          Container(
            decoration: BoxDecoration(
               border: Border.all(color: AppTheme.grayInactive.withValues(alpha: 0.2)),
               borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Cocción con Gas Local'),
                  subtitle: const Text('Carga operativa fija: MXN\$ 15.00'),
                  value: provider.useGas,
                  activeTrackColor: AppTheme.greenProfit.withValues(alpha: 0.5),
                  activeThumbColor: AppTheme.greenProfit,
                  onChanged: (val) => provider.toggleGas(val),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Cubiertos y Empaque (Delivery)'),
                  subtitle: const Text('Carga operativa fija: MXN\$ 8.50'),
                  value: provider.useEmpaque,
                  activeTrackColor: AppTheme.greenProfit.withValues(alpha: 0.5),
                  activeThumbColor: AppTheme.greenProfit,
                  onChanged: (val) => provider.toggleEmpaque(val),
                ),
              ],
            ),
          ),
       ],
     );
  }

  Widget _buildStep3Veredicto(RecipeProvider provider, dynamic recipe, List<Ingredient> alacena, NumberFormat formatter) {
     final dbIngredientsCost = recipe.getIngredientsCost(alacena);
     final dbTotalCost = recipe.getTotalCost(alacena);
     final dCostPerPortion = dbTotalCost / recipe.totalPortions;

     return Column(
        children: [
           Container(
             padding: const EdgeInsets.all(24),
             decoration: BoxDecoration(
               color: Colors.black87,
               borderRadius: BorderRadius.circular(20),
             ),
             child: Column(
                children: [
                  const Text('COSTO TOTAL DE PREPARACIÓN', style: TextStyle(color: Colors.white54, fontSize: 13, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(formatter.format(dbTotalCost), style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                       const Text('Insumos vinculados:', style: TextStyle(color: Colors.white70)),
                       Text(formatter.format(dbIngredientsCost), style: const TextStyle(color: AppTheme.greenProfit, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                       const Text('Gastos Invisibles:', style: TextStyle(color: Colors.white70)),
                       Text(formatter.format(recipe.hiddenCosts), style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(color: Colors.white24)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                       Text('Costo base por ${recipe.totalPortions} porción/es:', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                       Text(formatter.format(dCostPerPortion), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ],
             ),
           ),
           const SizedBox(height: 16),
           const Text(
             'Nota: El Margen Deseado lo podrás ajustar interactivamente en la pestaña de "Rentabilidad" una vez guardes el proyecto.',
             style: TextStyle(color: AppTheme.grayInactive, fontStyle: FontStyle.italic, fontSize: 13),
             textAlign: TextAlign.center,
           ),
        ],
     );
  }

  void _pedirCantidad(BuildContext context, Ingredient baseIngredient, RecipeProvider provider) {
    final TextEditingController controller = TextEditingController(text: '1.0');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Añadir ${baseIngredient.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('¿Qué cantidad usarás?', style: TextStyle(color: AppTheme.grayInactive.withValues(alpha: 0.8))),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: 'Cantidad en ${baseIngredient.unit}',
                prefixIcon: const Icon(Icons.scale),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              final val = double.tryParse(controller.text) ?? 1.0;
              provider.addIngredientFromAlacena(baseIngredient, val);
              Navigator.pop(context);
            },
            child: const Text('Agregar a Receta'),
          ),
        ],
      ),
    );
  }
}

class IngredientSearchDelegate extends SearchDelegate<Ingredient?> {
  final List<Ingredient> alacena;
  IngredientSearchDelegate(this.alacena);

  @override
  String get searchFieldLabel => 'Buscar en alacena...';

  @override
  List<Widget>? buildActions(BuildContext context) => [if (query.isNotEmpty) IconButton(icon: const Icon(Icons.clear), onPressed: () => query = '')];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => close(context, null));

  @override
  Widget buildResults(BuildContext context) => _buildList();

  @override
  Widget buildSuggestions(BuildContext context) => _buildList();

  Widget _buildList() {
    final currencyFormatter = NumberFormat.currency(symbol: 'MXN\$ ', decimalDigits: 2);
    final filtered = alacena.where((i) => i.name.toLowerCase().contains(query.toLowerCase())).toList();

    if (filtered.isEmpty) return const Center(child: Text('No se encontraron ingredientes.'));

    return ListView.builder(
      itemCount: filtered.length,
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final ingredient = filtered[index];
        final imageUrl = 'https://placehold.co/100x100/4CAF50/FFFFFF/png?text=${Uri.encodeComponent(ingredient.name)}';
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network(imageUrl, width: 50, height: 50, fit: BoxFit.cover)),
          title: Text(ingredient.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('${currencyFormatter.format(ingredient.cost)} por ${ingredient.unit}'),
          trailing: const Icon(Icons.add_circle, color: AppTheme.greenProfit),
          onTap: () => close(context, ingredient),
        );
      },
    );
  }
}
