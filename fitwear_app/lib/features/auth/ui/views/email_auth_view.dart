import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/router/app_router.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/core/widgets/app_text_field.dart';
import 'package:fit_wear/features/auth/ui/view_models/email_auth_view_model.dart';
import 'package:fit_wear/features/auth/ui/view_models/form_status.dart';
import 'package:fit_wear/features/auth/ui/widgets/auth_layout.dart';
import 'package:fit_wear/features/auth/ui/widgets/auth_navigation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

String? emailFieldErrorText(AppLocalizations l10n, EmailFieldError? error) => switch (error) {
  null => null,
  EmailFieldError.required => l10n.fieldRequired,
  EmailFieldError.invalidEmail => l10n.emailInvalid,
  EmailFieldError.nameTooShort => l10n.nameTooShort,
  EmailFieldError.weakPassword => l10n.passwordRules,
};

/// S10: email sign-in and sign-up.
class EmailAuthView extends StatefulWidget {
  const EmailAuthView({super.key});

  @override
  State<EmailAuthView> createState() => _EmailAuthViewState();
}

class _EmailAuthViewState extends State<EmailAuthView> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<EmailAuthViewModel>();
    return BlocConsumer<EmailAuthViewModel, EmailAuthState>(
      listenWhen: (previous, current) =>
          current.status == FormStatus.success && previous.status != current.status,
      listener: (context, state) => goAfterSignIn(context, state.result!),
      builder: (context, state) {
        final isRegister = state.mode == EmailAuthMode.register;
        String? error(EmailFieldError? local, String field) =>
            state.serverError(field) ??
            (state.showErrors ? emailFieldErrorText(l10n, local) : null);
        return AutofillGroup(
          child: AuthLayout(
            title: isRegister ? l10n.createAccount : l10n.signInWithEmail,
            children: [
              SegmentedButton<EmailAuthMode>(
                segments: [
                  ButtonSegment(value: EmailAuthMode.signIn, label: Text(l10n.signIn)),
                  ButtonSegment(value: EmailAuthMode.register, label: Text(l10n.createAccount)),
                ],
                selected: {state.mode},
                onSelectionChanged: (value) => viewModel.modeChanged(value.first),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (isRegister) ...[
                AppTextField(
                  label: l10n.nameLabel,
                  onChanged: viewModel.nameChanged,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  errorText: error(state.nameError, 'name'),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              AppTextField(
                label: l10n.emailLabel,
                onChanged: viewModel.emailChanged,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                textDirection: TextDirection.ltr,
                errorText: error(state.emailError, 'email'),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: l10n.passwordLabel,
                onChanged: viewModel.passwordChanged,
                onSubmitted: (_) => viewModel.submit(),
                obscureText: _obscure,
                textInputAction: TextInputAction.done,
                autofillHints: [
                  if (isRegister) AutofillHints.newPassword else AutofillHints.password,
                ],
                textDirection: TextDirection.ltr,
                hint: isRegister ? l10n.passwordRules : null,
                errorText: error(state.passwordError, 'password'),
                suffix: IconButton(
                  tooltip: _obscure ? l10n.showPassword : l10n.hidePassword,
                  icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              if (state.failure != null &&
                  state.serverError('email') == null &&
                  state.serverError('password') == null)
                InlineError(state.failure!.localizedMessage(l10n)),
              if (!isRegister)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: () => const ForgotPasswordRoute().push<void>(context),
                    child: Text(l10n.forgotPassword),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: isRegister ? l10n.createAccount : l10n.signIn,
                isLoading: state.isSubmitting,
                onPressed: viewModel.submit,
              ),
            ],
          ),
        );
      },
    );
  }
}
