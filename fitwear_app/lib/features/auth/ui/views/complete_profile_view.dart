import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/router/app_router.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/core/widgets/app_text_field.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/auth/ui/view_models/complete_profile_view_model.dart';
import 'package:fit_wear/features/auth/ui/view_models/form_status.dart';
import 'package:fit_wear/features/auth/ui/widgets/auth_layout.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// S11: name and acceptance of the terms. Required before using the account.
class CompleteProfileView extends StatelessWidget {
  const CompleteProfileView({required this.onSignOut, super.key});

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<CompleteProfileViewModel>();
    return BlocConsumer<CompleteProfileViewModel, CompleteProfileState>(
      listenWhen: (previous, current) =>
          current.status == FormStatus.success && previous.status != current.status,
      listener: (context, state) => const ProfileRoute().go(context),
      builder: (context, state) {
        if (state.loadStatus == FormStatus.submitting) {
          return const Scaffold(body: FwLoadingView());
        }
        if (state.loadStatus == FormStatus.failure) {
          return Scaffold(
            body: ErrorView(failure: state.failure!, onRetry: viewModel.load),
          );
        }
        return AuthLayout(
          canPop: false,
          title: l10n.completeProfileTitle,
          subtitle: l10n.completeProfileSubtitle,
          actions: [TextButton(onPressed: onSignOut, child: Text(l10n.signOut))],
          children: [
            AppTextField(
              label: l10n.nameLabel,
              initialValue: state.name,
              onChanged: viewModel.nameChanged,
              autofillHints: const [AutofillHints.name],
              maxLength: 80,
              errorText: state.showErrors && !state.nameValid ? l10n.nameTooShort : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            CheckboxListTile(
              value: state.acceptedTerms,
              onChanged: (value) => viewModel.acceptedChanged(value ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.acceptTerms),
              subtitle: state.showErrors && !state.acceptedTerms
                  ? Text(l10n.acceptTermsRequired)
                  : null,
            ),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                for (final document in state.documents)
                  TextButton(
                    onPressed: () => LegalRoute(slug: document.slug).push<void>(context),
                    child: Text(document.title),
                  ),
              ],
            ),
            if (state.failure != null) InlineError(state.failure!.localizedMessage(l10n)),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: l10n.continueAction,
              isLoading: state.isSubmitting,
              onPressed: viewModel.submit,
            ),
          ],
        );
      },
    );
  }
}
