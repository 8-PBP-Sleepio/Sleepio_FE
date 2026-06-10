import 'package:flutter/material.dart';

import 'pages/add_review_page.dart';
import 'models/hotel_model.dart';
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
      home: AddReviewPage(
        hotel: HotelModel(
          id: 1,
          name: "Grand Hotel Jakarta",
          description: "Luxury hotel in the heart of Jakarta",
          address: "Jl. Sudirman No. 123",
          city: "Central Jakarta",
          thumbnail:
              "https://images.unsplash.com/photo-1445019980597-93fa8acb246c?w=500",
          averageRating: 4.8,
        ),
      ),
    );
  }
}
