import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/router/app_router.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/auth/ui/view_models/sign_in_hub_view_model.dart';
import 'package:fit_wear/features/auth/ui/widgets/auth_layout.dart';
import 'package:fit_wear/features/auth/ui/widgets/auth_navigation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// S07: how would you like to sign in?
class SignInHubView extends StatelessWidget {
  const SignInHubView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<SignInHubViewModel, SignInHubState>(
      listenWhen: (previous, current) => current.result != null && previous.result == null,
      listener: (context, state) => goAfterSignIn(context, state.result!),
      builder: (context, state) {
        final viewModel = context.read<SignInHubViewModel>();
        return AuthLayout(
          showMark: true,
          title: l10n.signInTitle,
          subtitle: l10n.signInSubtitle,
          children: [
            AppButton(
              label: l10n.continueWithPhone,
              icon: Icons.phone_iphone_rounded,
              onPressed: state.isBusy ? null : () => const PhoneEntryRoute().push<void>(context),
            ),
            for (final provider in state.availableProviders) ...[
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: provider == SocialProvider.google
                    ? l10n.continueWithGoogle
                    : l10n.continueWithApple,
                icon: provider == SocialProvider.google
                    ? Icons.g_mobiledata_rounded
                    : Icons.apple_rounded,
                variant: AppButtonVariant.secondary,
                isLoading: state.busyProvider == provider,
                onPressed: state.isBusy ? null : () => viewModel.socialSignIn(provider),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.continueWithEmail,
              icon: Icons.alternate_email_rounded,
              variant: AppButtonVariant.text,
              onPressed: state.isBusy ? null : () => const EmailAuthRoute().push<void>(context),
            ),
            if (state.failure != null) InlineError(state.failure!.localizedMessage(l10n)),
            const SizedBox(height: AppSpacing.xl),
            const _LegalNote(),
          ],
        );
      },
    );
  }
}

/// "By continuing you agree...", with links to the documents.
class _LegalNote extends StatefulWidget {
  const _LegalNote();

  @override
  State<_LegalNote> createState() => _LegalNoteState();
}

class _LegalNoteState extends State<_LegalNote> {
  late final TapGestureRecognizer _terms = TapGestureRecognizer()
    ..onTap = () => const LegalRoute(slug: 'terms').push<void>(context);
  late final TapGestureRecognizer _privacy = TapGestureRecognizer()
    ..onTap = () => const LegalRoute(slug: 'privacy').push<void>(context);

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final base = context.textStyles.bodySmall?.copyWith(color: context.colors.onSurfaceVariant);
    final link = base?.copyWith(
      color: context.colors.primary,
      decoration: TextDecoration.underline,
      fontWeight: FontWeight.w600,
    );
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(text: l10n.legalNotePrefix),
          TextSpan(text: l10n.termsOfUse, style: link, recognizer: _terms),
          TextSpan(text: l10n.legalNoteAnd),
          TextSpan(text: l10n.privacyPolicy, style: link, recognizer: _privacy),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
