# CostoReal - Calculadora Gastronómica Profesional (PWA) 🍳💸

**CostoReal** es una aplicación multiplataforma (enfocada en PWA) diseñada para emprendedores gastronómicos. Permite calcular el costo real de preparación de recetas, considerando insumos, mermas y gastos ocultos (gas, empaques) para sugerir precios de venta basados en márgenes de ganancia deseados.

## 🚀 Características Principales

- **Gestión de Alacena (Local-First):** Control de insumos con persistencia en Hive. 
- **Creador de Recetas (Wizard):** Flujo guiado de 3 pasos (Insumos, Gastos Fijos, Veredicto).
- **Análisis de Rentabilidad:** Gráficas animadas de distribución de costos y mermas (3%).
- **Cálculo Reactivo:** Si el precio de un ingrediente cambia en la alacena, todas las recetas vinculadas se recalculan automáticamente.
- **Diseño Premium:** Inspirado en estética moderna con soporte para modo oscuro/claro (Material 3).

## 🛠️ Requisitos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Canal Stable recommended).
- [Dart SDK](https://dart.dev/get-started/sdk).
- Un navegador web (Chrome/Edge) para modo PWA.

## 📦 Instalación y Ejecución

1. **Clona el repositorio:**
   ```bash
   git clone <URL_DEL_REPOSITORIO>
   cd costo_real
   ```

2. **Obtén las dependencias:**
   ```bash
   flutter pub get
   ```

3. **Genera los adaptadores de Hive (Necesario para que funcione la persistencia):**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Ejecuta la aplicación:**
   ```bash
   # Para Web (PWA)
   flutter run -d chrome
   ```

## 🧩 Tecnologías Usadas

- **State Management:** Provider.
- **Base de Datos Local:** Hive (NoSQL).
- **Gráficas:** FlChart.
- **Fuentes:** Google Fonts.

---
*Desarrollado para el proyecto de Emprendimiento - UVP.*
