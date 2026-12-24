import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/router/app_router.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/profile/domain/models/profile_models.dart';
import 'package:fit_wear/features/profile/ui/view_models/addresses_view_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Saved places. Exact points are private: other members only see an area.
class AddressesView extends StatelessWidget {
  const AddressesView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<AddressesViewModel>();

    Future<void> openEditor([Address? address]) async {
      final saved = await AddressEditRoute(
        addressId: address?.id,
        $extra: address,
      ).push<bool>(context);
      if (saved ?? false) await viewModel.load();
    }

    return BlocConsumer<AddressesViewModel, AddressesState>(
      listenWhen: (previous, current) => current.actionFailure != null,
      listener: (context, state) =>
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.actionFailure!.localizedMessage(l10n)))),
      builder: (context, state) => Scaffold(
        appBar: AppBar(title: Text(l10n.savedPlaces)),
        floatingActionButton:
            state.status == LoadStatus.ready && state.canAdd && state.addresses.isNotEmpty
            ? FloatingActionButton.extended(
                onPressed: openEditor,
                icon: const Icon(Icons.add_location_alt_outlined),
                label: Text(l10n.addPlace),
              )
            : null,
        body: switch (state.status) {
          LoadStatus.loading => const FwLoadingView(),
          LoadStatus.failure => ErrorView(failure: state.failure!, onRetry: viewModel.load),
          LoadStatus.ready when state.addresses.isEmpty => EmptyView(
            icon: Icons.place_outlined,
            title: l10n.noPlacesTitle,
            message: l10n.noPlacesBody,
            actionLabel: l10n.addPlace,
            onAction: openEditor,
          ),
          LoadStatus.ready => RefreshIndicator(
            onRefresh: viewModel.load,
            child: ListView.separated(
              padding: EdgeInsets.fromLTRB(
                context.pageGutter(),
                AppSpacing.md,
                context.pageGutter(),
                AppSpacing.xxl * 2,
              ),
              itemCount: state.addresses.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final address = state.addresses[index];
                return _AddressCard(
                  address: address,
                  busy: state.busyId == address.id,
                  onEdit: () => openEditor(address),
                  onMakeDefault: address.isDefault ? null : () => viewModel.makeDefault(address),
                  onDelete: () => _confirmDelete(context, address),
                );
              },
            ),
          ),
        },
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Address address) async {
    final l10n = context.l10n;
    final viewModel = context.read<AddressesViewModel>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deletePlaceTitle(address.label)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l10n.delete)),
        ],
      ),
    );
    if (confirmed ?? false) await viewModel.delete(address);
  }
}

/// One saved place with its menu.
class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    required this.busy,
    required this.onEdit,
    required this.onDelete,
    this.onMakeDefault,
  });

  final Address address;
  final bool busy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onMakeDefault;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final subtitle = [address.area, address.city?.name].whereType<String>().join(', ');
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.card),
        onTap: busy ? null : onEdit,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Icon(
                address.isDefault ? Icons.home_rounded : Icons.place_outlined,
                color: context.colors.primary,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(child: Text(address.label, style: context.textStyles.titleMedium)),
                        if (address.isDefault) ...[
                          const SizedBox(width: AppSpacing.xs),
                          Chip(
                            label: Text(l10n.defaultPlace),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ],
                    ),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        style: context.textStyles.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (busy)
                const FwLoader.small()
              else
                PopupMenuButton<String>(
                  tooltip: l10n.moreActions,
                  onSelected: (action) => switch (action) {
                    'default' => onMakeDefault?.call(),
                    'delete' => onDelete(),
                    _ => onEdit(),
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
                    if (onMakeDefault != null)
                      PopupMenuItem(value: 'default', child: Text(l10n.makeDefault)),
                    PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
