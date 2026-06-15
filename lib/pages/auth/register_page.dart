import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../services/auth_service.dart';
import '../../widgets/google_sign_in_web_button.dart';
import 'loading_page.dart';
import 'login_page.dart';
import 'register_success_loading_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, this.initialEmail});

  final String? initialEmail;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  static const Color darkBlueTop = Color(0xFF244FA8);
  static const Color darkBlueBottom = Color(0xFF10295A);
  static const Color buttonBlue = Color(0xFF315DBB);
  static const String _defaultGoogleClientId =
      '682141103394-v1qdg3ij11se6ch029hvkimptd7ni74l.apps.googleusercontent.com';
  static const String _googleClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
    defaultValue: _defaultGoogleClientId,
  );
  static const String _googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: _defaultGoogleClientId,
  );
  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final nameC = TextEditingController();
  final emailC = TextEditingController();
  final passwordC = TextEditingController();
  StreamSubscription<GoogleSignInAuthenticationEvent>? _googleAuthSubscription;

  String? nameError;
  String? emailError;
  String? passwordError;
  String? registerError;
  String? googleError;

  bool obscurePassword = true;
  bool registerLoading = false;
  bool googleSignInReady = false;
  bool googleLoading = false;
  bool showLoginSuggestion = false;

  static String? get _googleOAuthClientId {
    final clientId = _googleClientId.trim();
    if (clientId.isNotEmpty) return clientId;

    final serverClientId = _googleServerClientId.trim();
    return serverClientId.isEmpty ? null : serverClientId;
  }

  static String? get _googleOAuthServerClientId {
    final serverClientId = _googleServerClientId.trim();
    if (serverClientId.isNotEmpty) return serverClientId;

    final clientId = _googleClientId.trim();
    return clientId.isEmpty ? null : clientId;
  }

  static String get _missingGoogleClientIdMessage {
    return 'Google client ID is not configured. Run Flutter with --dart-define=GOOGLE_CLIENT_ID=YOUR_WEB_CLIENT_ID.apps.googleusercontent.com.';
  }

  @override
  void initState() {
    super.initState();
    emailC.text = widget.initialEmail ?? '';
    nameC.addListener(_handleNameChanged);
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
        clientId: kIsWeb ? _googleOAuthClientId : null,
        serverClientId: kIsWeb ? null : _googleOAuthServerClientId,
      );

      if (kIsWeb && _googleAuthSubscription == null) {
        _googleAuthSubscription = _googleSignIn.authenticationEvents.listen(
          _handleGoogleAuthenticationEvent,
          onError: _handleGoogleAuthenticationError,
        );
      }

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
        googleError = 'Google sign up is not ready. Check OAuth configuration.';
      });
    }
  }

  Future<void> _handleGoogleAuthenticationEvent(
    GoogleSignInAuthenticationEvent event,
  ) async {
    if (!kIsWeb || googleLoading) return;

    final account = switch (event) {
      GoogleSignInAuthenticationEventSignIn() => event.user,
      GoogleSignInAuthenticationEventSignOut() => null,
    };
    if (account == null) return;

    setState(() {
      googleLoading = true;
      googleError = null;
    });

    try {
      await _completeGoogleRegister(account);
    } on AuthException catch (error) {
      if (!mounted) return;

      setState(() {
        googleError = error.message;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        googleError = 'Google sign up failed. Try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          googleLoading = false;
        });
      }
    }
  }

  void _handleGoogleAuthenticationError(Object error) {
    if (!mounted) return;

    setState(() {
      googleLoading = false;
      googleError = error is GoogleSignInException
          ? _googleErrorMessage(error)
          : 'Google sign up failed. Try again.';
    });
  }

  String _googleErrorMessage(GoogleSignInException error) {
    switch (error.code) {
      case GoogleSignInExceptionCode.canceled:
        return 'Google sign up was canceled. If this happened after choosing an account, check the OAuth client ID, SHA-1, and package name.';
      case GoogleSignInExceptionCode.clientConfigurationError:
        return 'Google sign up configuration is invalid. Check OAuth client ID, SHA-1, and package name.';
      case GoogleSignInExceptionCode.providerConfigurationError:
        return 'Google Play Services or provider configuration is not ready.';
      case GoogleSignInExceptionCode.uiUnavailable:
        return 'Google sign up UI is unavailable on this device.';
      case GoogleSignInExceptionCode.interrupted:
        return 'Google sign up was interrupted. Try again.';
      default:
        return error.description ?? 'Google sign up failed. Try again.';
    }
  }

  void _handleNameChanged() {
    final name = nameC.text.trim();

    setState(() {
      if (registerError != null) registerError = null;
      if (googleError != null) googleError = null;
      if (nameError != null) {
        nameError = name.isEmpty ? 'Name is required' : null;
      }
    });
  }

  void _handleEmailChanged() {
    final email = emailC.text.trim();

    setState(() {
      if (registerError != null) registerError = null;
      if (googleError != null) googleError = null;
      if (showLoginSuggestion) showLoginSuggestion = false;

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
      if (registerError != null) registerError = null;
      if (googleError != null) googleError = null;

      if (passwordError != null) {
        passwordError = _validatePassword(password);
      }
    });
  }

  bool validateFields() {
    final name = nameC.text.trim();
    final email = emailC.text.trim();
    final password = passwordC.text;

    setState(() {
      nameError = name.isEmpty ? 'Name is required' : null;

      emailError = email.isEmpty
          ? 'Email is required'
          : !_isValidEmail(email)
          ? 'Email is invalid'
          : null;

      passwordError = _validatePassword(password);
    });

    return nameError == null && emailError == null && passwordError == null;
  }

  void _goToLoginAfterRegister() {
    AuthService.currentSession = null;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => RegisterSuccessLoadingPage(
          initialEmail: emailC.text.trim(),
          successMessage: 'Registration successful. Please log in.',
        ),
      ),
    );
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

  void _goToLoginForExistingAccount() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => LoginPage(initialEmail: emailC.text.trim()),
      ),
    );
  }

  bool _isRegisteredEmailError(AuthException error) {
    final message = error.message.toLowerCase();

    return message.contains('email is already registered') ||
        message.contains('email already registered') ||
        message.contains('email has already been taken') ||
        message.contains('email already exists') ||
        message.contains('email sudah terdaftar') ||
        message.contains('email telah terdaftar') ||
        message.contains('email sudah digunakan') ||
        message.contains('email telah digunakan');
  }

  Future<void> register() async {
    if (registerLoading || googleLoading) return;

    FocusScope.of(context).unfocus();

    if (!validateFields()) return;

    setState(() {
      registerLoading = true;
      registerError = null;
      googleError = null;
      showLoginSuggestion = false;
    });

    try {
      await AuthService.register(
        name: nameC.text.trim(),
        email: emailC.text.trim(),
        password: passwordC.text,
      );

      if (!mounted) return;

      _goToLoginAfterRegister();
    } on AuthException catch (error) {
      if (!mounted) return;

      if (_isRegisteredEmailError(error)) {
        setState(() {
          emailError = 'Email is already registered';
          registerError = null;
          showLoginSuggestion = true;
        });
      } else {
        setState(() {
          registerError = error.message;
        });
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        registerError = 'Register failed. Try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          registerLoading = false;
        });
      }
    }
  }

  Future<void> _completeGoogleRegister(GoogleSignInAccount account) async {
    final idToken = account.authentication.idToken;

    if (idToken == null || idToken.isEmpty) {
      throw const AuthException(
        'Google did not return an ID token. Check the Google web client ID.',
      );
    }

    await AuthService.registerWithGoogle(idToken: idToken);

    if (!mounted) return;

    _goToLoading('Google sign up successful');
  }

  Future<void> registerWithGoogle() async {
    if (registerLoading || googleLoading) return;

    FocusScope.of(context).unfocus();

    setState(() {
      googleLoading = true;
      googleError = null;
      registerError = null;
    });

    try {
      if (!googleSignInReady) {
        await _initializeGoogleSignIn();
      }

      if (!mounted) return;

      if (kIsWeb) {
        setState(() {
          googleError = 'Use the Google button shown below to sign up.';
        });
        return;
      }

      if (_googleOAuthServerClientId == null) {
        setState(() {
          googleError = _missingGoogleClientIdMessage;
        });
        return;
      }

      if (!googleSignInReady) {
        setState(() {
          googleError ??=
              'Google sign up is not ready. Check OAuth configuration.';
        });
        return;
      }

      if (!_googleSignIn.supportsAuthenticate()) {
        setState(() {
          googleError = 'Google sign up is not supported on this platform.';
        });
        return;
      }

      final account = await _googleSignIn.authenticate();
      await _completeGoogleRegister(account);
    } on GoogleSignInException catch (error) {
      if (!mounted) return;

      setState(() {
        googleError = _googleErrorMessage(error);
      });
    } on AuthException catch (error) {
      if (!mounted) return;

      setState(() {
        googleError = error.message;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        googleError = 'Google sign up failed. Try again.';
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
    unawaited(_googleAuthSubscription?.cancel());
    nameC.removeListener(_handleNameChanged);
    nameC.dispose();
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
    final googleButtonWidth = (MediaQuery.sizeOf(context).width - 76)
        .clamp(200.0, 400.0)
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
                const SizedBox(height: 36),
                CustomInputField(
                  controller: nameC,
                  hintText: 'Name',
                  prefixIcon: Icons.person_outline,
                  hasError: nameError != null,
                  suffixIcon: nameError != null ? Icons.error : null,
                ),
                if (nameError != null) ...[
                  const SizedBox(height: 8),
                  ErrorMessageBox(message: nameError!),
                ],
                const SizedBox(height: 14),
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
                if (showLoginSuggestion) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 40,
                    child: OutlinedButton.icon(
                      onPressed: _goToLoginForExistingAccount,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white, width: 1.2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(Icons.login_rounded, size: 17),
                      label: const Text(
                        'GO TO LOGIN',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: .3,
                        ),
                      ),
                    ),
                  ),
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
                if (registerError != null) ...[
                  const SizedBox(height: 8),
                  ErrorMessageBox(message: registerError!),
                ],
                const SizedBox(height: 45),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: registerLoading || googleLoading
                        ? null
                        : register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonBlue,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: buttonBlue.withValues(
                        alpha: 0.65,
                      ),
                      disabledForegroundColor: Colors.white,
                      elevation: 5,
                      shadowColor: Colors.black26,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: registerLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'REGISTER',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: .3,
                            ),
                          ),
                  ),
                ),
                if (registerLoading) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Connecting to server...',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.72),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Expanded(child: Divider(color: Colors.white38)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'OR',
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
                if (kIsWeb)
                  buildGoogleSignInWebButton(
                    minimumWidth: googleButtonWidth,
                    isSignUp: true,
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton.icon(
                      onPressed: registerLoading || googleLoading
                          ? null
                          : registerWithGoogle,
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
                        googleLoading ? 'CONNECTING...' : 'SIGN UP WITH GOOGLE',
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
                if (kIsWeb && googleLoading) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Connecting to server...',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.72),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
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
