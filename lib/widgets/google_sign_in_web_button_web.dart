import 'package:flutter/widgets.dart';
import 'package:google_sign_in_web/web_only.dart' as google_web;

Widget buildGoogleSignInWebButton({
  double? minimumWidth,
  bool isSignUp = false,
}) {
  return SizedBox(
    width: double.infinity,
    height: 44,
    child: Center(
      child: google_web.renderButton(
        configuration: google_web.GSIButtonConfiguration(
          type: google_web.GSIButtonType.standard,
          theme: google_web.GSIButtonTheme.outline,
          size: google_web.GSIButtonSize.large,
          text: isSignUp
              ? google_web.GSIButtonText.signupWith
              : google_web.GSIButtonText.signinWith,
          shape: google_web.GSIButtonShape.rectangular,
          logoAlignment: google_web.GSIButtonLogoAlignment.left,
          minimumWidth: minimumWidth,
          locale: 'en',
        ),
      ),
    ),
  );
}
