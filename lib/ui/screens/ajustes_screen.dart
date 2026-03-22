import 'package:flutter/material.dart';

class AjustesScreen extends StatelessWidget {
  const AjustesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes', style: TextStyle(fontWeight: FontWeight.bold))),
      body: const Center(
        child: Text('Pantalla de Ajustes\nAquí se gestionarán configuraciones.', textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
      ),
    );
  }
}
