import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/app_theme.dart';
import 'providers/auth_provider.dart';
import 'routes/app_router.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AuthProvider()..init())],
      child: MaterialApp.router(
        title: 'InmobiCasita',
        theme: appTheme,
        routerConfig: createRouter(context), // go_router requiere que el Router se cree con context; si createRouter no tiene context, usa GoRouter.of(context) en redirect. Ajusta: createRouter(context) con un GlobalKey<NavigatorState> si hace falta.
      ),
    );
  }
}