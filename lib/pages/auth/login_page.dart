import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../services/auth_service.dart';
import '../../widgets/google_sign_in_web_button.dart';
import 'loading_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.initialEmail, this.registerSuccessMessage});

  final String? initialEmail;
  final String? registerSuccessMessage;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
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
  final emailC = TextEditingController();
  final passwordC = TextEditingController();
  StreamSubscription<GoogleSignInAuthenticationEvent>? _googleAuthSubscription;

  String? emailError;
  String? passwordError;
  String? loginError;
  String? googleError;

  bool obscurePassword = true;
  bool loginLoading = false;
  bool googleSignInReady = false;
  bool googleLoading = false;
  bool showRegisterSuggestion = false;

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
    emailC.addListener(_handleEmailChanged);
    passwordC.addListener(_handlePasswordChanged);
    unawaited(_initializeGoogleSignIn());

    if (widget.registerSuccessMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.registerSuccessMessage!,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF39C777),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(18),
            duration: const Duration(seconds: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      });
    }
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
        googleError = 'Google login is not ready. Check OAuth configuration.';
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
      await _completeGoogleLogin(account);
    } on AuthException catch (error) {
      if (!mounted) return;

      setState(() {
        googleError = error.message;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        googleError = 'Google login failed. Try again.';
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
          : 'Google login failed. Try again.';
    });
  }

  String _googleErrorMessage(GoogleSignInException error) {
    switch (error.code) {
      case GoogleSignInExceptionCode.canceled:
        return 'Google login was canceled. If this happened after choosing an account, check the OAuth client ID, SHA-1, and package name.';
      case GoogleSignInExceptionCode.clientConfigurationError:
        return 'Google login configuration is invalid. Check OAuth client ID, SHA-1, and package name.';
      case GoogleSignInExceptionCode.providerConfigurationError:
        return 'Google Play Services or provider configuration is not ready.';
      case GoogleSignInExceptionCode.uiUnavailable:
        return 'Google login UI is unavailable on this device.';
      case GoogleSignInExceptionCode.interrupted:
        return 'Google login was interrupted. Try again.';
      default:
        return error.description ?? 'Google login failed. Try again.';
    }
  }

  void _handleEmailChanged() {
    final email = emailC.text.trim();

    setState(() {
      if (loginError != null) loginError = null;
      if (showRegisterSuggestion) showRegisterSuggestion = false;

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
      if (loginError != null) loginError = null;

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

  void _goToRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RegisterPage(initialEmail: emailC.text.trim()),
      ),
    );
  }

  bool _isUnregisteredEmailError(AuthException error) {
    final message = error.message.toLowerCase();

    return message.contains('email not found') ||
        message.contains('email is incorrect') ||
        message.contains('email is not registered') ||
        message.contains('account is not registered') ||
        message.contains('not registered');
  }

  Future<void> _completeGoogleLogin(GoogleSignInAccount account) async {
    final idToken = account.authentication.idToken;

    if (idToken == null || idToken.isEmpty) {
      throw const AuthException(
        'Google did not return an ID token. Check the Google web client ID.',
      );
    }

    await AuthService.loginWithGoogle(idToken: idToken);

    if (!mounted) return;

    _goToLoading('Google login successful');
  }

  Future<void> login() async {
    if (loginLoading) return;

    FocusScope.of(context).unfocus();

    if (!validateFields()) return;

    setState(() {
      loginLoading = true;
      loginError = null;
      showRegisterSuggestion = false;
    });

    try {
      await AuthService.login(
        email: emailC.text.trim(),
        password: passwordC.text,
      );

      if (!mounted) return;

      _goToLoading('Login successful');
    } on AuthException catch (error) {
      if (!mounted) return;

      if (_isUnregisteredEmailError(error)) {
        setState(() {
          emailError = 'Email is not registered';
          loginError = null;
          showRegisterSuggestion = true;
        });
      } else {
        setState(() {
          loginError = error.message;
          showRegisterSuggestion = false;
        });
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        loginError = 'Login failed. Try again.';
        showRegisterSuggestion = false;
      });
    } finally {
      if (mounted) {
        setState(() {
          loginLoading = false;
        });
      }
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

      if (kIsWeb) {
        setState(() {
          googleError = 'Use the Google button shown below to sign in.';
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
              'Google login is not ready. Check OAuth configuration.';
        });
        return;
      }

      if (!_googleSignIn.supportsAuthenticate()) {
        setState(() {
          googleError = 'Google login is not supported on this platform.';
        });
        return;
      }

      final account = await _googleSignIn.authenticate();
      await _completeGoogleLogin(account);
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
        googleError = 'Google login failed. Try again.';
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
                if (showRegisterSuggestion) ...[
                  const SizedBox(height: 8),
                  RegisterSuggestionBox(onRegister: _goToRegister),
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
                if (loginError != null) ...[
                  const SizedBox(height: 8),
                  ErrorMessageBox(message: loginError!),
                ],
                const SizedBox(height: 65),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: loginLoading ? null : login,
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
                    child: loginLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'LOGIN',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: .3,
                            ),
                          ),
                  ),
                ),
                if (loginLoading) ...[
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
                  buildGoogleSignInWebButton(minimumWidth: googleButtonWidth)
                else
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
                        googleLoading ? 'CONNECTING...' : 'LOGIN WITH GOOGLE',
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

class RegisterSuggestionBox extends StatelessWidget {
  const RegisterSuggestionBox({super.key, required this.onRegister});

  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F9FF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFDCE6FF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            offset: const Offset(0, 6),
            blurRadius: 14,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFFE6EEFF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.person_add_alt_1,
              color: _LoginPageState.buttonBlue,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'New to Sleepio?',
                  style: TextStyle(
                    color: Color(0xFF1E3A5F),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Create an account to continue.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color(0xFF6C7890),
                    fontSize: 10,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 34,
            child: ElevatedButton(
              onPressed: onRegister,
              style: ElevatedButton.styleFrom(
                backgroundColor: _LoginPageState.buttonBlue,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 13),
                minimumSize: const Size(84, 34),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              child: const Text(
                'REGISTER',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
