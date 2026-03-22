import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../data/models/ingredient.dart';
import '../../data/models/recipe.dart';

class AlacenaScreen extends StatelessWidget {
  const AlacenaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(symbol: 'MXN\$ ', decimalDigits: 2);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Alacena', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<Ingredient>('alacena_box').listenable(),
        builder: (context, Box<Ingredient> box, _) {
          if (box.values.isEmpty) {
            return const Center(child: Text('Tu alacena está vacía.'));
          }
           // Use map structure to keep hive keys intact for edit/delete
           final items = box.toMap().entries.toList();

          return ListView.builder(
            padding: const EdgeInsets.all(24.0),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final ingredientKey = items[index].key;
              final ingredient = items[index].value;
              
              // Generador de imágenes dinámicas tipo placeholder
              final imageUrl = 'https://placehold.co/150x150/4CAF50/FFFFFF/png?text=${Uri.encodeComponent(ingredient.name)}';
               // Add UUID to prevent image cache issues
               final cacheBusterUrl = '$imageUrl&no_cache=${ingredient.id}';
              
               return Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: AppTheme.grayInactive.withValues(alpha: 0.2)),
                ),
                margin: const EdgeInsets.only(bottom: 16),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                       ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          cacheBusterUrl,
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            width: 80,
                            height: 80,
                            color: AppTheme.grayInactive.withValues(alpha: 0.2),
                            child: const Icon(Icons.inventory_2, color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(ingredient.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                            const SizedBox(height: 6),
                             Text(
                              currencyFormatter.format(ingredient.cost),
                              style: const TextStyle(
                                  color: AppTheme.greenProfit,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.grayInactive.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text('Unidad: ${ingredient.unit}', style: const TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                      ),
                       Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: AppTheme.greenProfit),
                              onPressed: () => _showIngredientForm(context, box, ingredientKey, ingredient),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: AppTheme.redAlert),
                              onPressed: () => _confirmDelete(context, box, ingredientKey, ingredient),
                            ),
                          ],
                        )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showIngredientForm(context, Hive.box<Ingredient>('alacena_box'), null, null),
        backgroundColor: AppTheme.greenProfit,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Nuevo', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  void _showIngredientForm(BuildContext context, Box<Ingredient> box, dynamic key, Ingredient? ingredient) {
    final isEditing = ingredient != null;
    final nameCtrl = TextEditingController(text: ingredient?.name ?? '');
    final costCtrl = TextEditingController(text: ingredient != null ? ingredient.cost.toString() : '');
    final unitCtrl = TextEditingController(text: ingredient?.unit ?? 'kg');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) {
         return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 Text(isEditing ? 'Editar Insumo' : 'Nuevo Insumo', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                 const SizedBox(height: 24),
                 TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Nombre Ej. Harina', border: OutlineInputBorder()),
                 ),
                 const SizedBox(height: 16),
                 Row(
                   children: [
                      Expanded(
                        child: TextField(
                          controller: costCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'Costo Base MXN\$', border: OutlineInputBorder()),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextField(
                          controller: unitCtrl,
                          decoration: const InputDecoration(labelText: 'Por Unidad (kg, L, pza)', border: OutlineInputBorder()),
                        ),
                      ),
                   ],
                 ),
                 const SizedBox(height: 24),
                 SizedBox(
                   width: double.infinity,
                   child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: AppTheme.greenProfit
                      ),
                      onPressed: () {
                         final name = nameCtrl.text.trim();
                         final unit = unitCtrl.text.trim();
                         final cost = double.tryParse(costCtrl.text.trim()) ?? 0.0;
                         if (name.isEmpty || cost <= 0 || unit.isEmpty) return;

                         final newIngredient = Ingredient(
                            id: isEditing ? ingredient.id : DateTime.now().millisecondsSinceEpoch.toString(),
                            name: name,
                            cost: cost,
                            unit: unit,
                         );

                         if (isEditing) {
                            box.put(key, newIngredient);
                         } else {
                            box.add(newIngredient);
                         }
                         Navigator.pop(context);
                      },
                      icon: const Icon(Icons.save),
                      label: const Text('Guardar Insumo en Alacena'),
                   ),
                 ),
                 const SizedBox(height: 24),
              ],
            ),
         );
      }
    );
  }

  void _confirmDelete(BuildContext context, Box<Ingredient> box, dynamic key, Ingredient ingredient) {
    // Validar si está en uso
    final recipesBox = Hive.box<Recipe>('recipes_box');
    final recipesUsing = recipesBox.values.where((r) => r.ingredients.any((i) => i.id == ingredient.id)).toList();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('¿Eliminar Insumo?'),
         content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               Text('Se borrará permanentemente "${ingredient.name}".'),
               if (recipesUsing.isNotEmpty) ...[
                 const SizedBox(height: 16),
                 Container(
                   padding: const EdgeInsets.all(12),
                   decoration: BoxDecoration(color: AppTheme.redAlert.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                   child: Text(
                      '¡Cuidado! Este insumo se usa en ${recipesUsing.length} receta/s. Si lo borras, sus costos históricos se conservarán pero no podrás modificarlo ni agregarlo a nuevas recetas sin volver a crearlo.',
                      style: const TextStyle(color: AppTheme.redAlert, fontSize: 13, fontWeight: FontWeight.bold)
                   ),
                 ),
               ]
            ],
         ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.redAlert),
            onPressed: () {
              box.delete(key);
              Navigator.pop(context);
            },
            child: const Text('Borrar Forzosamente'),
          ),
        ],
      ),
    );
  }
}
