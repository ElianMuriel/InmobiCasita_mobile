import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/public/home_screen.dart';
import '../screens/public/about_screen.dart';
import '../screens/public/propiedades_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/admin/admin_scaffold.dart';

GoRouter createRouter(BuildContext context) {
  return GoRouter(
    initialLocation: '/',
    redirect: (ctx, state) {
      final auth = ctx.read<AuthProvider>();
      if (auth.loading) return null;
      if (state.uri.path == '/admin') return '/admin/dashboard';
      final isLogin = state.matchedLocation == '/login';
      final isRegister = state.matchedLocation == '/register';
      final isAdmin = state.matchedLocation.startsWith('/admin');
      
      if (isAdmin && !isLogin && !isRegister) {
        if (!auth.isAuthenticated) return '/login';
        // Solo verificar isAdmin si ya está autenticado
        if (auth.isAuthenticated && !auth.isAdmin) {
          return '/';
        }
      }
      if (isLogin && auth.isAuthenticated && auth.isAdmin) {
        return '/admin/dashboard';
      }
      if (isLogin && auth.isAuthenticated && !auth.isAdmin) {
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
      GoRoute(path: '/about', builder: (_, __) => const AboutScreen()),
      GoRoute(path: '/propiedades', builder: (_, __) => const PropiedadesScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/admin', builder: (_, __) => const AdminScaffold(), routes: [
        GoRoute(path: 'dashboard', builder: (_, __) => const _AdminChild(route: 'dashboard')),
        GoRoute(path: 'propietarios', builder: (_, __) => const _AdminChild(route: 'propietarios')),
        GoRoute(path: 'clientes', builder: (_, __) => const _AdminChild(route: 'clientes')),
        GoRoute(path: 'inmuebles', builder: (_, __) => const _AdminChild(route: 'inmuebles')),
        GoRoute(path: 'tipos-inmueble', builder: (_, __) => const _AdminChild(route: 'tipos-inmueble')),
        GoRoute(path: 'visitas', builder: (_, __) => const _AdminChild(route: 'visitas')),
        GoRoute(path: 'contratos', builder: (_, __) => const _AdminChild(route: 'contratos')),
        GoRoute(path: 'pagos', builder: (_, __) => const _AdminChild(route: 'pagos')),
        GoRoute(path: 'roles', builder: (_, __) => const _AdminChild(route: 'roles')),
      ]),
    ],
  );
}

class _AdminChild extends StatelessWidget {
  const _AdminChild({required this.route});
  final String route;
  @override
  Widget build(BuildContext context) => AdminScaffold(activeRoute: route);
}