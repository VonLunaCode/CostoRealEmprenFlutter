import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/recipe_provider.dart';
import '../../core/theme.dart';
import '../../data/models/ingredient.dart';

class RentabilidadScreen extends StatefulWidget {
  const RentabilidadScreen({super.key});

  @override
  State<RentabilidadScreen> createState() => _RentabilidadScreenState();
}

class _RentabilidadScreenState extends State<RentabilidadScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _animation = CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack);
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recipeProvider = context.watch<RecipeProvider>();
    final recipe = recipeProvider.selectedRecipe;
    final savedRecipes = recipeProvider.savedRecipes;
    final alacena = recipeProvider.alacena;
    final currencyFormatter = NumberFormat.currency(symbol: 'MXN\$ ', decimalDigits: 2);

    Widget content;

    if (savedRecipes.isEmpty) {
      content = const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.pie_chart_outline, size: 80, color: AppTheme.grayInactive),
            SizedBox(height: 24),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'No hay recetas guardadas.\nCrea tu primera receta para analizar su impacto financiero.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: AppTheme.grayInactive),
              ),
            ),
          ],
        ),
      );
    } else if (recipe == null) {
      content = const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.touch_app, size: 80, color: AppTheme.grayInactive),
            SizedBox(height: 24),
            Text(
              'Selecciona una receta arriba para analizar su Veredicto.',
              style: TextStyle(fontSize: 16, color: AppTheme.grayInactive),
            ),
          ],
        ),
      );
    } else {
      double insumosPerc = 70.0;
      double ocultosPerc = 30.0;
      
      final double insumosCosto = recipe.getProductionCost(alacena); // Incluye 3% mermas
      final double ocultosCosto = recipe.hiddenCosts; // Ya son Gas y Empaque sumados constantes
      final double totalCosto = recipe.getTotalCost(alacena);

      if (totalCosto > 0) {
        insumosPerc = (insumosCosto / totalCosto) * 100;
        ocultosPerc = (ocultosCosto / totalCosto) * 100;
      }
      
      content = _buildRentabilidadActiva(context, recipe, recipeProvider, alacena, currencyFormatter, insumosPerc, ocultosPerc, insumosCosto, ocultosCosto);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rentabilidad (Veredicto)', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          if (savedRecipes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 24.0, right: 24.0, top: 24.0, bottom: 8.0),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Receta Analizada',
                  prefixIcon: const Icon(Icons.receipt_long),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: recipe?.id,
                    isExpanded: true,
                    items: savedRecipes.map((r) => DropdownMenuItem(value: r.id, child: Text(r.name))).toList(),
                    onChanged: (id) {
                      if (id != null) {
                        final selected = savedRecipes.firstWhere((r) => r.id == id);
                        recipeProvider.selectRecipe(selected);
                      }
                    },
                  ),
                ),
              ),
            ),
          Expanded(child: content),
        ],
      ),
    );
  }

  Widget _buildRentabilidadActiva(
      BuildContext context, dynamic recipe, RecipeProvider provider, List<Ingredient> alacena, NumberFormat currencyFormatter, double insumosPerc, double ocultosPerc, double insumosCosto, double ocultosCosto) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFinancialConfig(provider, recipe),
          const SizedBox(height: 32),
          const Text(
            'Distribución de Costos de Preparación',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          SizedBox(
            height: 250,
            child: AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  return PieChart(
                    PieChartData(
                      sectionsSpace: 4,
                      centerSpaceRadius: 50,
                      startDegreeOffset: -90,
                      sections: [
                        PieChartSectionData(
                          color: AppTheme.greenProfit,
                          value: insumosPerc > 0 ? insumosPerc * _animation.value : 1,
                          title: '${insumosPerc.toStringAsFixed(1)}%',
                          radius: 50 * _animation.value,
                          titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        PieChartSectionData(
                          color: AppTheme.grayInactive.withValues(alpha: 0.8),
                          value: ocultosPerc > 0 ? ocultosPerc * _animation.value : 1,
                          title: '${ocultosPerc.toStringAsFixed(1)}%',
                          radius: 40 * _animation.value,
                          titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ],
                    ),
                  );
                }),
          ),
          const SizedBox(height: 48),
          _buildLegendItem('Insumos (+ 3% de Mermas)', AppTheme.greenProfit, currencyFormatter.format(insumosCosto)),
          const SizedBox(height: 16),
          _buildLegendItem('Gastos Fijos (Gas, Empaque)', AppTheme.grayInactive.withValues(alpha: 0.8), currencyFormatter.format(ocultosCosto)),
          const Divider(height: 48),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.greenProfit.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.greenProfit.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: const Text(
                        'Precio Total Sugerido (Lote)',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                      ),
                    ),
                    Text(
                      currencyFormatter.format(recipe.getSalesPrice(alacena)),
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: AppTheme.greenProfit),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Precio sugerido por porción:',
                      style: TextStyle(fontSize: 14, color: AppTheme.grayInactive, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      currencyFormatter.format(recipe.getSalesPricePerPortion(alacena)),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.greenProfit),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Fórmula Profesional: Precio = Costo Total / (1 - MargenDeseado)',
                  style: TextStyle(fontSize: 12, color: AppTheme.grayInactive, fontStyle: FontStyle.italic),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialConfig(RecipeProvider provider, dynamic recipe) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.grayInactive.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Configuración Financiera', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Margen Deseado', style: TextStyle(color: AppTheme.grayInactive, fontSize: 15)),
              Text('${recipe.desiredMargin.toStringAsFixed(0)}%', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
            ],
          ),
          Slider(
            value: recipe.desiredMargin,
            min: 0,
            max: 100,
            divisions: 20,
            activeColor: AppTheme.greenProfit,
            label: '${recipe.desiredMargin.toStringAsFixed(0)}%',
            onChanged: (val) {
              provider.updateSelectedDesiredMargin(val);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String title, Color color, String amount) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87)),
        ),
        Text(amount, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
