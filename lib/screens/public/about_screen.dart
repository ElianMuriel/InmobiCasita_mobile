import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sobre Nosotros')),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Text(
          'InmobiCasita - Información de la empresa, misión, visión y valores.',
        ),
      ),
    );
  }
}