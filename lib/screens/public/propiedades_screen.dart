import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PropiedadesScreen extends StatelessWidget {
  const PropiedadesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Propiedades'),
        leading: IconButton(
          icon: const Icon(Icons.home),
          onPressed: () => context.go('/'),
        ),
      ),
      body: const Center(child: Text('Catálogo de propiedades.')),
    );
  }
}