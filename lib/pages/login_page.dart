import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'loading_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const Color darkBlueTop = Color(0xFF244FA8);
  static const Color darkBlueBottom = Color(0xFF10295A);
  static const Color buttonBlue = Color(0xFF315DBB);
  static const String _googleClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
  );
  static const String _googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );
  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final emailC = TextEditingController();
  final passwordC = TextEditingController();

  String? emailError;
  String? passwordError;
  String? googleError;

  bool obscurePassword = true;
  bool googleSignInReady = false;
  bool googleLoading = false;

  @override
  void initState() {
    super.initState();
    emailC.addListener(_handleEmailChanged);
    passwordC.addListener(_handlePasswordChanged);
    unawaited(_initializeGoogleSignIn());
  }

  bool _isValidEmail(String email) {
    return _emailRegex.hasMatch(email);
  }

  String? _validatePassword(String password) {
    if (password.isEmpty) return 'Password is required';
    if (password.length < 6) return 'Password minimum 6 characters';
    return null;
  }

  Future<void> _initializeGoogleSignIn() async {
    try {
      await _googleSignIn.initialize(
        clientId: _googleClientId.isEmpty ? null : _googleClientId,
        serverClientId: _googleServerClientId.isEmpty
            ? null
            : _googleServerClientId,
      );

      if (!mounted) return;

      setState(() {
        googleSignInReady = true;
      });
    } on GoogleSignInException catch (error) {
      if (!mounted) return;

      setState(() {
        googleSignInReady = false;
        googleError = _googleErrorMessage(error);
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        googleSignInReady = false;
        googleError = 'Google login belum siap. Cek konfigurasi OAuth.';
      });
    }
  }

  String _googleErrorMessage(GoogleSignInException error) {
    switch (error.code) {
      case GoogleSignInExceptionCode.canceled:
        return 'Login Google dibatalkan';
      case GoogleSignInExceptionCode.clientConfigurationError:
        return 'Konfigurasi Google login belum benar. Cek OAuth client, SHA-1, dan package name.';
      case GoogleSignInExceptionCode.providerConfigurationError:
        return 'Google Play Services atau konfigurasi provider belum siap.';
      case GoogleSignInExceptionCode.uiUnavailable:
        return 'Tampilan Google login tidak tersedia di device ini.';
      case GoogleSignInExceptionCode.interrupted:
        return 'Login Google terhenti. Coba lagi.';
      default:
        return error.description ?? 'Login Google gagal. Coba lagi.';
    }
  }

  void _handleEmailChanged() {
    final email = emailC.text.trim();

    setState(() {
      if (emailError != null) {
        emailError = email.isEmpty
            ? 'Email is required'
            : !_isValidEmail(email)
            ? 'Email is invalid'
            : null;
      }
    });
  }

  void _handlePasswordChanged() {
    final password = passwordC.text;

    setState(() {
      if (passwordError != null) {
        passwordError = _validatePassword(password);
      }
    });
  }

  bool validateFields() {
    final email = emailC.text.trim();
    final password = passwordC.text;

    setState(() {
      emailError = email.isEmpty
          ? 'Email is required'
          : !_isValidEmail(email)
          ? 'Email is invalid'
          : null;

      passwordError = _validatePassword(password);
    });

    return emailError == null && passwordError == null;
  }

  void _goToLoading(String successMessage) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => LoadingPage(
          showLoginSuccess: true,
          loginSuccessMessage: successMessage,
        ),
      ),
    );
  }

  void login() {
    FocusScope.of(context).unfocus();

    if (validateFields()) {
      _goToLoading('Login berhasil');
    }
  }

  Future<void> loginWithGoogle() async {
    if (googleLoading) return;

    FocusScope.of(context).unfocus();

    setState(() {
      googleLoading = true;
      googleError = null;
    });

    try {
      if (!googleSignInReady) {
        await _initializeGoogleSignIn();
      }

      if (!mounted) return;

      if (!googleSignInReady) {
        setState(() {
          googleError ??= 'Google login belum siap. Cek konfigurasi OAuth.';
        });
        return;
      }

      if (!_googleSignIn.supportsAuthenticate()) {
        setState(() {
          googleError = 'Google login belum didukung di platform ini.';
        });
        return;
      }

      await _googleSignIn.authenticate();

      if (!mounted) return;

      _goToLoading('Login Google berhasil');
    } on GoogleSignInException catch (error) {
      if (!mounted) return;

      setState(() {
        googleError = _googleErrorMessage(error);
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        googleError = 'Login Google gagal. Coba lagi.';
      });
    } finally {
      if (mounted) {
        setState(() {
          googleLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    emailC.removeListener(_handleEmailChanged);
    passwordC.removeListener(_handlePasswordChanged);
    emailC.dispose();
    passwordC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final emailIsValid = _isValidEmail(emailC.text.trim());
    final logoWidth = (MediaQuery.sizeOf(context).width - 76)
        .clamp(230.0, 270.0)
        .toDouble();

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: MediaQuery.of(context).size.height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [darkBlueTop, darkBlueBottom],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 38),
            child: Column(
              children: [
                const SizedBox(height: 68),
                Image.asset('assets/images/sleepio_logo.png', width: logoWidth),
                const SizedBox(height: 42),
                CustomInputField(
                  controller: emailC,
                  hintText: 'Email',
                  prefixIcon: Icons.email_outlined,
                  hasError: emailError != null,
                  hasSuccess: emailError == null && emailIsValid,
                  keyboardType: TextInputType.emailAddress,
                  suffixIcon: emailError != null
                      ? Icons.error
                      : emailIsValid
                      ? Icons.check_circle_outline
                      : null,
                ),
                if (emailError != null) ...[
                  const SizedBox(height: 8),
                  ErrorMessageBox(message: emailError!),
                ],
                const SizedBox(height: 14),
                CustomInputField(
                  controller: passwordC,
                  hintText: 'Password',
                  prefixIcon: Icons.lock_outline,
                  hasError: passwordError != null,
                  obscureText: obscurePassword,
                  suffixIcon: passwordError != null
                      ? Icons.error
                      : obscurePassword
                      ? Icons.visibility_off
                      : Icons.visibility,
                  onSuffixTap: passwordError != null
                      ? null
                      : () {
                          setState(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                ),
                if (passwordError != null) ...[
                  const SizedBox(height: 8),
                  ErrorMessageBox(message: passwordError!),
                ],
                const SizedBox(height: 65),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonBlue,
                      foregroundColor: Colors.white,
                      elevation: 5,
                      shadowColor: Colors.black26,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'LOGIN',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: .3,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Expanded(child: Divider(color: Colors.white38)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'ATAU',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: .4,
                        ),
                      ),
                    ),
                    const Expanded(child: Divider(color: Colors.white38)),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: googleLoading ? null : loginWithGoogle,
                    icon: googleLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: buttonBlue,
                            ),
                          )
                        : const GoogleLogoMark(),
                    label: Text(
                      googleLoading ? 'MENGHUBUNGKAN...' : 'LOGIN DENGAN GOOGLE',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: .3,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF1E3A5F),
                      disabledBackgroundColor: Colors.white,
                      disabledForegroundColor: const Color(0xFF1E3A5F),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                if (googleError != null) ...[
                  const SizedBox(height: 8),
                  ErrorMessageBox(message: googleError!),
                ],
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CustomInputField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;
  final bool obscureText;
  final bool hasError;
  final bool hasSuccess;
  final TextInputType? keyboardType;

  const CustomInputField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.suffixIcon,
    this.onSuffixTap,
    this.obscureText = false,
    this.hasError = false,
    this.hasSuccess = false,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: const TextStyle(
        color: Color(0xFF1E3A5F),
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: Color(0xFF7A869A), fontSize: 12),
        filled: true,
        fillColor: Colors.white,
        prefixIcon: Icon(prefixIcon, size: 18, color: const Color(0xFF6C7890)),
        suffixIcon: suffixIcon == null
            ? null
            : GestureDetector(
                onTap: onSuffixTap,
                child: Icon(
                  suffixIcon,
                  size: 18,
                  color: hasError
                      ? const Color(0xFFFF5C5C)
                      : hasSuccess
                      ? const Color(0xFF39C777)
                      : const Color(0xFF6C7890),
                ),
              ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: BorderSide(
            color: hasError
                ? const Color(0xFFFF4D4D)
                : hasSuccess
                ? const Color(0xFF39C777)
                : Colors.transparent,
            width: hasSuccess ? 1.6 : 1.4,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(7),
          borderSide: BorderSide(
            color: hasError
                ? const Color(0xFFFF4D4D)
                : hasSuccess
                ? const Color(0xFF39C777)
                : Colors.white,
            width: hasSuccess ? 1.6 : 1.4,
          ),
        ),
      ),
    );
  }
}

class GoogleLogoMark extends StatelessWidget {
  const GoogleLogoMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFDADCE0)),
      ),
      child: const Text(
        'G',
        style: TextStyle(
          color: Color(0xFF315DBB),
          fontSize: 14,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class ErrorMessageBox extends StatelessWidget {
  final String message;

  const ErrorMessageBox({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFFFDCDC),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        children: [
          const Icon(Icons.error, color: Color(0xFFFF5C5C), size: 15),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFFFF3B3B),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
