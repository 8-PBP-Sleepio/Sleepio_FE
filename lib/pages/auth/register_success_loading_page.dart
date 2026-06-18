import 'dart:async';

import 'package:flutter/material.dart';

import 'login_page.dart';

class RegisterSuccessLoadingPage extends StatefulWidget {
  const RegisterSuccessLoadingPage({super.key, required this.initialEmail});

  final String initialEmail;

  @override
  State<RegisterSuccessLoadingPage> createState() =>
      _RegisterSuccessLoadingPageState();
}

class _RegisterSuccessLoadingPageState
    extends State<RegisterSuccessLoadingPage> {
  static const Color loaderBlue = Color(0xFF315DBB);
  static const Duration transitionDelay = Duration(milliseconds: 850);

  @override
  void initState() {
    super.initState();
    unawaited(_goToLoginAfterDelay());
  }

  Future<void> _goToLoginAfterDelay() async {
    await Future<void>.delayed(transitionDelay);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => LoginPage(initialEmail: widget.initialEmail),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SizedBox(
          width: 30,
          height: 30,
          child: CircularProgressIndicator(strokeWidth: 3, color: loaderBlue),
        ),
      ),
    );
  }
}
