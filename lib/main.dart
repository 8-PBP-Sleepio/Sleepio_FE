// import 'package:flutter/material.dart';
// import 'pages/splash_page.dart';

// void main() {
//   runApp(const SleepioApp());
// }

// class SleepioApp extends StatelessWidget {
//   const SleepioApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Sleepio',
//       home: const SplashPage(),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'pages/booking/booking_page.dart';
import 'theme/app_colors.dart';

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

      theme: ThemeData(
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: Colors.white,
        visualDensity: VisualDensity.compact,
        colorScheme: const ColorScheme.light(
          primary: AppColors.primary,
          secondary: AppColors.secondary,
        ),
      ),

      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(0.92)),
          child: child ?? const SizedBox.shrink(),
        );
      },

      home: const BookingPage(),
    );
  }
}
