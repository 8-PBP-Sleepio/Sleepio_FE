import 'package:flutter/material.dart';
import 'pages/splash_page.dart';

void main() {
  runApp(const SleepioApp());
}

class SleepioApp extends StatelessWidget {
  const SleepioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sleepio',
      home: const SplashPage(),
    );
  }
}
