import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('InmobiCasita')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('TU CASA DE ENSUEÑO', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Terrenos, casas, departamentos, locales comerciales.'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/propiedades'),
              child: const Text('Ver Propiedades'),
            ),
            Consumer<AuthProvider>(
              builder: (context, auth, child) {
                // Si está autenticado como admin, ir directo al dashboard
                if (auth.isAuthenticated && auth.isAdmin) {
                  return TextButton(
                    onPressed: () => context.go('/admin/dashboard'),
                    child: const Text('Panel de Administración'),
                  );
                }
                // Si no está autenticado o no es admin, ir a login
                return TextButton(
                  onPressed: () => context.go('/login'),
                  child: const Text('Administración'),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}