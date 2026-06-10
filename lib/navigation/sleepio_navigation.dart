import 'package:flutter/material.dart';

import '../pages/home_page.dart';

void openSleepioTab(BuildContext context, int index) {
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => HomePage(initialIndex: index)),
    (route) => false,
  );
}
