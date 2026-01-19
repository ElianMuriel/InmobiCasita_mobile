import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'dashboard_screen.dart';
import 'propietarios_screen.dart';
import 'clientes_screen.dart';
import 'inmuebles_screen.dart';
import 'tipos_inmueble_screen.dart';
import 'visitas_screen.dart';
import 'contratos_screen.dart';
import 'pagos_screen.dart';
import 'roles_screen.dart';

class AdminScaffold extends StatelessWidget {
  const AdminScaffold({super.key, this.activeRoute});

  final String? activeRoute;

  @override
  Widget build(BuildContext context) {
    final r = activeRoute ?? 'dashboard';
    return Scaffold(
      appBar: AppBar(title: const Text('Admin'), actions: [
        IconButton(icon: const Icon(Icons.logout), onPressed: () async {
          await context.read<AuthProvider>().logout();
          if (context.mounted) context.go('/login');
        }),
      ]),
      drawer: Drawer(
        child: ListView(
          children: [
            ListTile(title: const Text('Dashboard'), onTap: () => context.go('/admin/dashboard')),
            ListTile(title: const Text('Propietarios'), onTap: () => context.go('/admin/propietarios')),
            ListTile(title: const Text('Clientes'), onTap: () => context.go('/admin/clientes')),
            ListTile(title: const Text('Inmuebles'), onTap: () => context.go('/admin/inmuebles')),
            ListTile(title: const Text('Tipos Inmueble'), onTap: () => context.go('/admin/tipos-inmueble')),
            ListTile(title: const Text('Visitas'), onTap: () => context.go('/admin/visitas')),
            ListTile(title: const Text('Contratos'), onTap: () => context.go('/admin/contratos')),
            ListTile(title: const Text('Pagos'), onTap: () => context.go('/admin/pagos')),
            ListTile(title: const Text('Roles'), onTap: () => context.go('/admin/roles')),
          ],
        ),
      ),
      body: _body(r),
    );
  }

  Widget _body(String route) {
    switch (route) {
      case 'dashboard': return const DashboardScreen();
      case 'propietarios': return const PropietariosScreen();
      case 'clientes': return const ClientesScreen();
      case 'inmuebles': return const InmueblesScreen();
      case 'tipos-inmueble': return const TiposInmuebleScreen();
      case 'visitas': return const VisitasScreen();
      case 'contratos': return const ContratosScreen();
      case 'pagos': return const PagosScreen();
      case 'roles': return const RolesScreen();
      default: return const DashboardScreen();
    }
  }
}