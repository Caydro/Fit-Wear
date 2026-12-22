import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/profile/ui/view_models/legal_view_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// S12: a legal document as plain, selectable text.
class LegalView extends StatelessWidget {
  const LegalView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<LegalViewModel>();
    return BlocBuilder<LegalViewModel, LegalState>(
      builder: (context, state) => Scaffold(
        appBar: AppBar(title: Text(state.document?.title ?? '')),
        body: switch (state.status) {
          LoadStatus.loading => const FwLoadingView(),
          LoadStatus.failure => ErrorView(failure: state.failure!, onRetry: viewModel.load),
          LoadStatus.ready => SelectionArea(
            child: ListView(
              padding: context.pagePadding(AppSpacing.lg),
              children: [
                Text(state.document!.body, style: context.textStyles.bodyLarge),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  context.l10n.documentVersion(state.document!.version),
                  style: context.textStyles.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        },
      ),
    );
  }
}
