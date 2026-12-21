import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/core/widgets/app_text_field.dart';
import 'package:fit_wear/features/auth/ui/view_models/form_status.dart';
import 'package:fit_wear/features/auth/ui/view_models/phone_entry_view_model.dart';
import 'package:fit_wear/features/auth/ui/widgets/auth_layout.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// S08: phone number.
class PhoneEntryView extends StatelessWidget {
  const PhoneEntryView({required this.onCodeSent, super.key, this.title, this.subtitle});

  /// Opens the code screen for the number the code was sent to.
  final Future<void> Function(BuildContext context, String phone, Duration resendIn) onCodeSent;
  final String? title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<PhoneEntryViewModel>();
    return BlocConsumer<PhoneEntryViewModel, PhoneEntryState>(
      listenWhen: (previous, current) =>
          current.status == FormStatus.success && previous.status != current.status,
      listener: (context, state) async {
        viewModel.acknowledge();
        await onCodeSent(context, state.sentTo!, state.resendIn ?? Duration.zero);
      },
      builder: (context, state) => AuthLayout(
        title: title ?? l10n.phoneTitle,
        subtitle: subtitle ?? l10n.phoneSubtitle,
        children: [
          AppTextField(
            label: l10n.phoneLabel,
            hint: l10n.phoneHint,
            onChanged: viewModel.inputChanged,
            onSubmitted: (_) => viewModel.submit(),
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.telephoneNumber],
            textDirection: TextDirection.ltr,
            prefixIcon: Icons.phone_iphone_rounded,
            autofocus: true,
            errorText: state.showInvalid ? l10n.phoneInvalid : null,
          ),
          if (state.failure != null) InlineError(state.failure!.localizedMessage(l10n)),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: l10n.sendCode,
            isLoading: state.isSubmitting,
            onPressed: viewModel.submit,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.phoneSmsNote,
            style: context.textStyles.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
