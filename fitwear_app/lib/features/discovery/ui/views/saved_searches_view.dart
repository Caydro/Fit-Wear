import 'dart:async';

import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/discovery/domain/models/discovery_models.dart';
import 'package:fit_wear/features/discovery/ui/view_models/saved_searches_view_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// S14 saved searches: open one, switch its alerts, swipe to delete.
class SavedSearchesView extends StatelessWidget {
  const SavedSearchesView({required this.onOpen, super.key});

  final void Function(BuildContext context, SavedSearch search) onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<SavedSearchesViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.savedSearches)),
      body: BlocConsumer<SavedSearchesViewModel, SavedSearchesState>(
        listenWhen: (a, b) => b.actionFailure != null && a.actionFailure != b.actionFailure,
        listener: (context, state) =>
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.actionFailure!.localizedMessage(l10n)))),
        builder: (context, state) => switch (state.status) {
          LoadStatus.loading => const Center(child: FwLoader()),
          LoadStatus.failure => ErrorView(failure: state.failure!, onRetry: viewModel.load),
          LoadStatus.ready when state.searches.isEmpty => EmptyView(
            icon: Icons.bookmark_border_rounded,
            title: l10n.savedSearchesEmptyTitle,
            message: l10n.savedSearchesEmptyBody,
          ),
          LoadStatus.ready => RefreshIndicator(
            onRefresh: viewModel.load,
            child: ListView.separated(
              padding: context.listPadding,
              itemCount: state.searches.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final search = state.searches[index];
                final filters = search.filters;
                final summary = [
                  if (filters.query.isNotEmpty) '"${filters.query}"',
                  if (filters.activeCount > 0) l10n.filtersCount(filters.activeCount),
                ].join(' · ');
                return Dismissible(
                  key: ValueKey(search.id),
                  direction: DismissDirection.endToStart,
                  background: ColoredBox(
                    color: context.colors.errorContainer,
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          color: context.colors.onErrorContainer,
                        ),
                      ),
                    ),
                  ),
                  onDismissed: (_) {
                    unawaited(viewModel.delete(search));
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(l10n.savedSearchDeleted)));
                  },
                  child: ListTile(
                    title: Text(search.name),
                    subtitle: summary.isEmpty ? null : Text(summary),
                    onTap: () => onOpen(context, search),
                    trailing: Tooltip(
                      message: l10n.newItemAlerts,
                      child: Switch(
                        value: search.alertEnabled,
                        onChanged: state.busyIds.contains(search.id)
                            ? null
                            : (on) => viewModel.setAlert(search, enabled: on),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        },
      ),
    );
  }
}
