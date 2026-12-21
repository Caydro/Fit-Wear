import 'package:fit_wear/core/router/app_router.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:material_ui/material_ui.dart';

/// Where to go after any successful sign-in.
void goAfterSignIn(BuildContext context, SignInResult result) {
  if (!result.user.isProfileComplete) {
    const CompleteProfileRoute().go(context);
  } else {
    const ProfileRoute().go(context);
  }
}
