import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/admin_home.dart';
import 'screens/home_public.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'InmobiCasita',
      initialRoute: '/',
      routes: {
        '/': (context) => HomePublic(),
        '/login': (context) => LoginScreen(),
        '/admin': (context) => AdminHome(),
      },
    );
  }
}
