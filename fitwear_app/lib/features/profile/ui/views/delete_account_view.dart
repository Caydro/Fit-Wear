import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/router/app_router.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/app_text_field.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/core/widgets/section_card.dart';
import 'package:fit_wear/features/auth/ui/view_models/form_status.dart';
import 'package:fit_wear/features/auth/ui/widgets/auth_layout.dart';
import 'package:fit_wear/features/profile/domain/models/profile_models.dart';
import 'package:fit_wear/features/profile/ui/view_models/delete_account_view_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// S50: download your data, then delete the account.
class DeleteAccountView extends StatelessWidget {
  const DeleteAccountView({required this.onOpenLink, super.key});

  final void Function(String url) onOpenLink;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<DeleteAccountViewModel>();
    return BlocConsumer<DeleteAccountViewModel, DeleteAccountState>(
      listenWhen: (previous, current) =>
          current.status == FormStatus.success && previous.status != current.status,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.accountDeleted)));
        const HomeRoute().go(context);
      },
      builder: (context, state) => Scaffold(
        appBar: AppBar(title: Text(l10n.deleteAccount)),
        body: SafeArea(
          child: ListView(
            padding: context.pagePadding(AppSpacing.lg),
            children: [
              Text(l10n.deleteAccountBody, style: context.textStyles.bodyLarge),
              const SizedBox(height: AppSpacing.lg),
              SectionCard(
                title: l10n.yourData,
                children: [
                  SectionTile(
                    icon: Icons.download_rounded,
                    title: switch (state.export?.state) {
                      DataExportState.ready => l10n.downloadData,
                      DataExportState.pending => l10n.exportPreparing,
                      _ => l10n.requestDataCopy,
                    },
                    subtitle: state.exportFailure?.localizedMessage(l10n),
                    trailing: state.isRequestingExport
                        ? const SizedBox.square(dimension: 20)
                        : null,
                    onTap: switch (state.export) {
                      DataExport(state: DataExportState.ready, downloadUrl: final url?) =>
                        () => onOpenLink(url),
                      DataExport(state: DataExportState.pending) => viewModel.loadExport,
                      _ => viewModel.requestExport,
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              if (state.needsPassword) ...[
                AppTextField(
                  label: l10n.passwordLabel,
                  obscureText: true,
                  onChanged: viewModel.passwordChanged,
                  autofillHints: const [AutofillHints.password],
                  textDirection: TextDirection.ltr,
                  errorText: state.passwordError,
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: state.confirmed,
                onChanged: (value) => viewModel.confirmedChanged(value ?? false),
                title: Text(l10n.deleteAccountConfirm),
              ),
              if (state.failure != null && state.passwordError == null)
                InlineError(state.failure!.localizedMessage(l10n)),
              const SizedBox(height: AppSpacing.lg),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: context.colors.error,
                  foregroundColor: context.colors.onError,
                ),
                icon: state.isDeleting
                    ? FwLoader.small(color: context.colors.onError)
                    : const Icon(Icons.delete_forever_outlined),
                label: Text(l10n.deleteAccountAction),
                onPressed: state.canDelete && !state.isDeleting ? viewModel.delete : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
