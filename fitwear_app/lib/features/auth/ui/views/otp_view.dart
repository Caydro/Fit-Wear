import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/phone_number.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/core/widgets/otp_code_field.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/auth/ui/view_models/form_status.dart';
import 'package:fit_wear/features/auth/ui/view_models/otp_view_model.dart';
import 'package:fit_wear/features/auth/ui/widgets/auth_layout.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// S09: the 6-digit code. Used for sign-in and for verifying a new phone.
class OtpView extends StatefulWidget {
  const OtpView({required this.onVerified, super.key, this.codeLength = 6});

  final void Function(BuildContext context, SignInResult result) onVerified;
  final int codeLength;

  @override
  State<OtpView> createState() => _OtpViewState();
}

class _OtpViewState extends State<OtpView> {
  final _fieldKey = GlobalKey<OtpCodeFieldState>();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<OtpViewModel>();
    return BlocConsumer<OtpViewModel, OtpState>(
      listener: (context, state) {
        if (state.status == FormStatus.success && state.result != null) {
          widget.onVerified(context, state.result!);
        } else if (state.status == FormStatus.failure) {
          _fieldKey.currentState?.clear();
        }
      },
      listenWhen: (previous, current) =>
          previous.status != current.status || previous.attempt != current.attempt,
      builder: (context, state) {
        return AuthLayout(
          title: l10n.otpTitle,
          subtitle: l10n.otpSubtitle(formatPhoneForDisplay(state.phone)),
          children: [
            OtpCodeField(
              key: _fieldKey,
              length: widget.codeLength,
              semanticLabel: l10n.otpFieldLabel,
              hasError: state.status == FormStatus.failure,
              enabled: state.status != FormStatus.submitting,
              onCompleted: viewModel.submit,
            ),
            if (state.status == FormStatus.submitting)
              const Padding(
                padding: EdgeInsets.only(top: AppSpacing.md),
                child: Center(child: FwLoader.small()),
              ),
            if (state.failure != null) InlineError(state.failure!.localizedMessage(l10n)),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: state.canResend ? l10n.resendCode : l10n.resendIn(state.secondsUntilResend),
              variant: AppButtonVariant.text,
              isLoading: state.isResending,
              onPressed: state.canResend ? viewModel.resend : null,
            ),
            AppButton(
              label: l10n.changeNumber,
              variant: AppButtonVariant.text,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
        );
      },
    );
  }
}
