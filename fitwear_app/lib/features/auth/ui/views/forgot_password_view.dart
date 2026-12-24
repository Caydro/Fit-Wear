import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/core/widgets/app_text_field.dart';
import 'package:fit_wear/features/auth/ui/view_models/forgot_password_view_model.dart';
import 'package:fit_wear/features/auth/ui/view_models/form_status.dart';
import 'package:fit_wear/features/auth/ui/widgets/auth_layout.dart';
import 'package:fit_wear/features/auth/ui/widgets/auth_navigation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Two steps on one page: ask for a code, then set the new password.
class ForgotPasswordView extends StatelessWidget {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<ForgotPasswordViewModel>();
    return BlocConsumer<ForgotPasswordViewModel, ForgotPasswordState>(
      listenWhen: (previous, current) =>
          current.status == FormStatus.success && previous.status != current.status,
      listener: (context, state) => goAfterSignIn(context, state.result!),
      builder: (context, state) {
        final error =
            state.failure == null ||
                state.serverError('code') != null ||
                state.serverError('password') != null
            ? null
            : InlineError(state.failure!.localizedMessage(l10n));
        if (state.step == ForgotStep.email) {
          return AuthLayout(
            title: l10n.forgotTitle,
            subtitle: l10n.forgotSubtitle,
            children: [
              AppTextField(
                label: l10n.emailLabel,
                initialValue: state.email,
                onChanged: viewModel.emailChanged,
                onSubmitted: (_) => viewModel.sendCode(),
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textDirection: TextDirection.ltr,
              ),
              ?error,
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: l10n.sendCode,
                isLoading: state.isSubmitting,
                onPressed: state.emailValid ? viewModel.sendCode : null,
              ),
            ],
          );
        }
        return AuthLayout(
          title: l10n.resetTitle,
          subtitle: l10n.resetSubtitle(state.email.trim()),
          children: [
            AppTextField(
              label: l10n.codeLabel,
              onChanged: viewModel.codeChanged,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              textDirection: TextDirection.ltr,
              errorText: state.serverError('code'),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: l10n.newPasswordLabel,
              onChanged: viewModel.passwordChanged,
              obscureText: true,
              autofillHints: const [AutofillHints.newPassword],
              textDirection: TextDirection.ltr,
              hint: l10n.passwordRules,
              errorText: state.serverError('password'),
            ),
            ?error,
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: l10n.resetPassword,
              isLoading: state.isSubmitting,
              onPressed: state.codeValid && state.passwordValid ? viewModel.reset : null,
            ),
            AppButton(
              label: l10n.useAnotherEmail,
              variant: AppButtonVariant.text,
              onPressed: viewModel.backToEmail,
            ),
          ],
        );
      },
    );
  }
}
