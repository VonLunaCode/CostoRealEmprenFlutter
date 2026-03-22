import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/recipe_provider.dart';
import '../../core/theme.dart';

class StickyBottomBar extends StatelessWidget {
  const StickyBottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    final recipeProvider = context.watch<RecipeProvider>();
    final recipe = recipeProvider.currentRecipe;
    final alacena = recipeProvider.alacena;
    final currencyFormatter = NumberFormat.currency(symbol: 'MXN\$ ', decimalDigits: 2);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
      decoration: BoxDecoration(
        color: Colors.black87,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            offset: const Offset(0, -4),
            blurRadius: 10,
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Costo Total de Preparación',
                  style: TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      currencyFormatter.format(recipe.getTotalCost(alacena)),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.5),
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'Precio: ${currencyFormatter.format(recipe.getSalesPrice(alacena))}',
                      style: const TextStyle(
                        fontSize: 22,
                        color: AppTheme.greenProfit,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
              ElevatedButton(
              onPressed: () {
                // TODO: Lógica para guardar
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.greenProfit,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: const Text('Guardar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
