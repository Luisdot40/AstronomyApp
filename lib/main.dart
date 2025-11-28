// lib/main.dart
import 'package:flutter/material.dart';

import 'pages/home_page.dart';
import 'pages/add_observation_page.dart';
import 'pages/about_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AstronomyApp());
}

class AstronomyApp extends StatelessWidget {
  const AstronomyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Observaciones del Cielo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF123456), // puedes cambiar el color
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const HomePage(),
        '/add': (_) => const AddObservationPage(),
        '/about': (_) => const AboutPage(),
        // 👇 Ya NO definimos '/detail' aquí.
      },
    );
  }
}
