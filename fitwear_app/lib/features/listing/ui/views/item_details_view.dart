import 'dart:math' as math;

import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/l10n/label_helpers.dart';
import 'package:fit_wear/core/router/home_leading.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/core/widgets/avatar.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/core/widgets/network_photo.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/core/widgets/user_text.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/ui/view_models/item_details_view_model.dart';
import 'package:fit_wear/features/listing/ui/widgets/item_card_tile.dart';
import 'package:fit_wear/features/listing/ui/widgets/listing_labels.dart';
import 'package:fit_wear/features/safety/safety.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// What the buyer tapped on someone else's listing.
enum DealIntent { buy, offer, exchange, request }

/// S22: one listing. Buyers see the deal buttons; the owner sees edit, pause and delete.
class ItemDetailsView extends StatelessWidget {
  const ItemDetailsView({
    required this.onOpenGallery,
    required this.onOpenSeller,
    required this.onEdit,
    required this.onShare,
    required this.onDealIntent,
    required this.onDeleted,
    super.key,
    this.favoriteAction,
    this.footer,
    this.onMessage,
    this.onReport,
  });

  /// Report someone else's item.
  final void Function(BuildContext context, ItemDetails item)? onReport;

  /// "Message" for other people's items; opens the chat with the owner.
  final void Function(BuildContext context, ItemDetails item)? onMessage;

  /// Heart in the top bar for other people's live items.
  final Widget Function(ItemDetails item)? favoriteAction;

  /// Shown under the details, e.g. similar items.
  final Widget? footer;

  final void Function(BuildContext context, List<ItemPhoto> photos, int index) onOpenGallery;
  final void Function(BuildContext context, SellerSummary seller) onOpenSeller;
  final void Function(BuildContext context, ItemDetails item) onEdit;
  final void Function(ItemDetails item) onShare;
  final void Function(BuildContext context, ItemDetails item, DealIntent intent) onDealIntent;
  final void Function(BuildContext context) onDeleted;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<ItemDetailsViewModel>();
    return BlocConsumer<ItemDetailsViewModel, ItemDetailsState>(
      listenWhen: (previous, current) =>
          (current.deleted && !previous.deleted) ||
          (current.actionFailure != null && previous.actionFailure != current.actionFailure),
      listener: (context, state) {
        if (state.deleted) {
          onDeleted(context);
        } else {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.actionFailure!.localizedMessage(l10n))));
        }
      },
      builder: (context, state) {
        final item = state.item;
        if (state.status == LoadStatus.loading && item == null) {
          return Scaffold(
            appBar: AppBar(leading: homeLeading(context)),
            body: const FwLoadingView(),
          );
        }
        if (item == null) {
          return Scaffold(
            appBar: AppBar(leading: homeLeading(context)),
            body: ErrorView(failure: state.failure!, onRetry: viewModel.load),
          );
        }
        final actions = _actions(context, item);
        final bar = item.isOwner
            ? _OwnerBar(item: item, busy: state.busyAction, onEdit: () => onEdit(context, item))
            : _BuyerBar(
                item: item,
                onIntent: (intent) => onDealIntent(context, item, intent),
                onMessage: onMessage == null ? null : () => onMessage!(context, item),
              );
        void openPhoto(int index) => onOpenGallery(context, item.photos, index);

        if (context.fitsTwoPanes) {
          return Scaffold(
            appBar: AppBar(leading: homeLeading(context), actions: actions),
            body: SafeArea(
              top: false,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: AppSpacing.md,
                        bottom: AppSpacing.md,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadii.card),
                        child: PaneScope(
                          child: _Photos(item: item, onOpen: openPhoto),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: PaneScope(
                      child: Column(
                        children: [
                          Expanded(child: _details(context, item, viewModel)),
                          BottomActionBar(child: bar),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        final size = MediaQuery.sizeOf(context);
        return Scaffold(
          body: _details(
            context,
            item,
            viewModel,
            header: SliverAppBar(
              pinned: true,
              leading: homeLeading(context),
              expandedHeight: math.min(size.width * _photoRatio, size.height * _maxPhotoHeight),
              actions: actions,
              flexibleSpace: FlexibleSpaceBar(
                background: _Photos(item: item, onOpen: openPhoto),
              ),
            ),
          ),
          bottomNavigationBar: BottomActionBar(child: bar),
        );
      },
    );
  }

  /// Photo height compared to its width, and the most of the screen it may take.
  static const double _photoRatio = 1.1;
  static const double _maxPhotoHeight = 0.55;

  Widget _details(
    BuildContext context,
    ItemDetails item,
    ItemDetailsViewModel viewModel, {
    Widget? header,
  }) => RefreshIndicator(
    onRefresh: viewModel.load,
    child: Builder(
      builder: (context) => CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          ?header,
          SliverPadding(
            padding: context.pagePadding(),
            sliver: SliverList.list(children: _content(context, item)),
          ),
          if (footer != null) SliverToBoxAdapter(child: footer),
        ],
      ),
    ),
  );

  List<Widget> _actions(BuildContext context, ItemDetails item) => [
    if (!item.isOwner && item.status == ItemStatus.active) ?favoriteAction?.call(item),
    if (!item.isOwner && onReport != null)
      IconButton(
        tooltip: context.l10n.report,
        icon: const Icon(Icons.flag_outlined),
        onPressed: () => onReport!(context, item),
      ),
    if (item.status == ItemStatus.active)
      IconButton(
        tooltip: context.l10n.share,
        icon: const Icon(Icons.ios_share_rounded),
        onPressed: () => onShare(item),
      ),
  ];

  List<Widget> _content(BuildContext context, ItemDetails item) {
    final l10n = context.l10n;
    final moderation = item.isOwner ? moderationText(l10n, item.status, item.moderationNote) : null;
    final language = Localizations.localeOf(context).languageCode;
    final colors = context.colors;
    final text = context.textStyles;
    final price = priceLabel(l10n, language, item.dealType, item.price);
    final details = <(String, String)>[
      if (item.categoryName != null)
        (
          l10n.categoryTitle,
          [item.parentCategoryName, item.categoryName].whereType<String>().join(' · '),
        ),
      if (item.audience != null) (l10n.audienceTitle, audienceLabel(l10n, item.audience!)),
      if (item.materials.isNotEmpty || item.materialOther != null)
        (
          l10n.materialTitle,
          [...item.materials.map((m) => m.name), ?item.materialOther].join(', '),
        ),
      if (item.colors.isNotEmpty) (l10n.colourTitle, item.colors.join(', ')),
      if (item.tags.isNotEmpty) (l10n.styleTitle, item.tags.map((t) => t.name).join(', ')),
      for (final entry in item.measurements.entries)
        (
          _measureName(l10n, entry.key),
          l10n.cmValue((entry.value / 10).toStringAsFixed(entry.value % 10 == 0 ? 0 : 1)),
        ),
    ];
    return [
      if (moderation != null)
        Card(
          color: context.colors.tertiaryContainer,
          child: ListTile(leading: const Icon(Icons.policy_outlined), title: Text(moderation)),
        ),
      if (item.isOwner && item.status != ItemStatus.active) _StatusBanner(item: item),
      if (price.isNotEmpty)
        Text(
          price,
          style: text.headlineSmall?.copyWith(
            color: item.dealType == DealType.exchange ? colors.primary : null,
          ),
        ),
      if (item.negotiable)
        Text(l10n.negotiable, style: text.labelMedium?.copyWith(color: colors.onSurfaceVariant)),
      const SizedBox(height: AppSpacing.xs),
      Text(item.title ?? l10n.untitledItem, style: text.titleLarge),
      const SizedBox(height: AppSpacing.sm),
      Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          if (item.sizeLabel != null)
            Chip(
              avatar: const Icon(Icons.straighten_rounded, size: 18),
              label: Text(item.sizeLabel!),
            ),
          if (item.condition != null) Chip(label: Text(conditionLabel(l10n, item.condition!))),
          if (item.displayBrand != null) Chip(label: Text(item.displayBrand!)),
          if (item.brandIsLocal)
            Chip(
              avatar: const Icon(Icons.storefront_outlined, size: 18),
              label: Text(l10n.localBrand),
            ),
        ],
      ),
      if (item.sizeConversions != null)
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xs),
          child: Text(
            l10n.shoeConversions(
              '${item.sizeConversions!['uk']}',
              '${item.sizeConversions!['us_men']}',
              '${item.sizeConversions!['us_women']}',
            ),
            style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ),
      if (item.description != null) ...[
        const SizedBox(height: AppSpacing.lg),
        UserText(item.description!, style: text.bodyLarge),
      ],
      if (details.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.lg),
        for (final (label, value) in details)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 120,
                  child: Text(
                    label,
                    style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
                Expanded(child: Text(value, style: text.bodyMedium)),
              ],
            ),
          ),
      ],
      if (item.dealType?.acceptsExchange ?? false) ...[
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.lookingForTitle, style: text.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(
          [
            item.wantedText,
            if (item.wantedCategories.isNotEmpty)
              item.wantedCategories.map((c) => c.name).join(', '),
          ].whereType<String>().where((s) => s.isNotEmpty).join('\n').ifEmpty(l10n.openToOffers),
          style: text.bodyMedium,
        ),
      ],
      const SizedBox(height: AppSpacing.lg),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(Icons.place_outlined, color: colors.primary),
        title: Text([item.area, item.city].whereType<String>().join(', ').ifEmpty(l10n.notSet)),
        subtitle: Text(l10n.approximateArea),
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(Icons.local_shipping_outlined, color: colors.primary),
        title: Text(
          [
            if (item.deliveryMeetup) l10n.deliveryMeetup,
            if (item.deliveryShipping) l10n.deliveryShipping,
          ].join(' · '),
        ),
        subtitle: item.deliveryShipping && item.shippingPaidBy != null
            ? Text(
                item.shippingPaidBy == ShippingPayer.buyer
                    ? l10n.shippingBuyerPays
                    : l10n.shippingSellerPays,
              )
            : null,
      ),
      const Divider(height: AppSpacing.xl),
      _SellerCard(seller: item.seller, onTap: () => onOpenSeller(context, item.seller)),
      const SizedBox(height: AppSpacing.md),
      if (item.isOwner)
        Text(
          l10n.viewCount(item.viewsCount),
          style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
    ];
  }

  static String _measureName(AppLocalizations l10n, String key) => switch (key) {
    'chest' => l10n.measureChest,
    'waist' => l10n.measureWaist,
    'length' => l10n.measureLength,
    'sleeve' => l10n.measureSleeve,
    'inseam' => l10n.measureInseam,
    _ => l10n.measureFootLength,
  };
}

/// A fallback for empty text.
extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}

/// The item's photos, one at a time.
class _Photos extends StatefulWidget {
  const _Photos({required this.item, required this.onOpen});

  final ItemDetails item;
  final ValueChanged<int> onOpen;

  @override
  State<_Photos> createState() => _PhotosState();
}

class _PhotosState extends State<_Photos> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final photos = widget.item.photos;
    if (photos.isEmpty) return const NetworkPhoto(url: null);
    final width = MediaQuery.sizeOf(context).width;
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          itemCount: photos.length,
          onPageChanged: (page) => setState(() => _page = page),
          itemBuilder: (context, index) {
            final image = GestureDetector(
              onTap: () => widget.onOpen(index),
              child: NetworkPhoto(url: photos[index].mediumUrl, decodeWidth: width),
            );
            return index == 0 ? Hero(tag: itemHeroTag(widget.item.id), child: image) : image;
          },
        ),
        if (photos.length > 1)
          PositionedDirectional(
            bottom: AppSpacing.md,
            start: 0,
            end: 0,
            child: ExcludeSemantics(
              // On its own dark pill, so the dots show on light photos too.
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black38,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxs),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < photos.length; i++)
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == _page ? AppSpacing.md : AppSpacing.xs,
                            height: AppSpacing.xs,
                            decoration: BoxDecoration(
                              color: i == _page ? Colors.white : Colors.white60,
                              borderRadius: BorderRadius.circular(AppRadii.pill),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Tells the owner why others can't see the item.
class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.item});

  final ItemDetails item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final message = switch (item.status) {
      ItemStatus.draft => l10n.draftBanner,
      ItemStatus.paused => l10n.pausedBanner,
      ItemStatus.pendingReview => l10n.pendingReviewBanner,
      ItemStatus.hidden => l10n.hiddenBanner,
      _ => statusLabel(l10n, item.status),
    };
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: context.colors.secondaryContainer,
        borderRadius: BorderRadius.circular(AppRadii.input),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded),
          const SizedBox(width: AppSpacing.xs),
          Expanded(child: Text(message, style: context.textStyles.bodyMedium)),
        ],
      ),
    );
  }
}

/// The owner, leading to their profile.
class _SellerCard extends StatelessWidget {
  const _SellerCard({required this.seller, required this.onTap});

  final SellerSummary seller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final facts = [
      if (seller.ratingCount > 0)
        l10n.ratingSummary(seller.ratingAvg.toStringAsFixed(1), seller.ratingCount)
      else
        l10n.noRatingsYet,
      if (seller.memberSince != null) l10n.memberSinceYear(seller.memberSince!.year),
    ].join(' · ');
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: Row(
        children: [
          Avatar(size: 56, url: seller.avatarUrl, name: seller.name),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        seller.name ?? l10n.unnamedMember,
                        style: context.textStyles.titleMedium,
                      ),
                    ),
                    if (seller.isPhoneVerified) ...[
                      const SizedBox(width: AppSpacing.xxs),
                      Icon(
                        Icons.verified_rounded,
                        size: 18,
                        color: context.tokens.success,
                        semanticLabel: l10n.phoneVerifiedBadge,
                      ),
                    ],
                  ],
                ),
                Text(
                  facts,
                  style: context.textStyles.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

/// What a visitor can do: message, exchange, offer, buy or ask.
class _BuyerBar extends StatelessWidget {
  const _BuyerBar({required this.item, required this.onIntent, this.onMessage});

  final ItemDetails item;
  final ValueChanged<DealIntent> onIntent;
  final VoidCallback? onMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (item.status != ItemStatus.active) {
      return AppButton(label: statusLabel(l10n, item.status), onPressed: null);
    }
    final type = item.dealType;
    return Row(
      children: [
        if (onMessage != null) ...[
          IconButton.outlined(
            tooltip: l10n.messageMember,
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            onPressed: onMessage,
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        if (type?.acceptsExchange ?? false)
          Expanded(
            child: AppButton(
              label: l10n.proposeExchange,
              variant: type == DealType.exchange
                  ? AppButtonVariant.primary
                  : AppButtonVariant.secondary,
              onPressed: () => onIntent(DealIntent.exchange),
            ),
          ),
        if (type == DealType.exchangeOrSell) const SizedBox(width: AppSpacing.sm),
        if (type?.needsPrice ?? false)
          Expanded(
            child: AppButton(
              label: item.negotiable ? l10n.makeOffer : l10n.buyNow,
              onPressed: () => onIntent(item.negotiable ? DealIntent.offer : DealIntent.buy),
            ),
          ),
        if (type == DealType.giveAway)
          Expanded(
            child: AppButton(label: l10n.askForIt, onPressed: () => onIntent(DealIntent.request)),
          ),
      ],
    );
  }
}

/// What the owner can do: edit, pause or delete.
class _OwnerBar extends StatelessWidget {
  const _OwnerBar({required this.item, required this.busy, required this.onEdit});

  final ItemDetails item;
  final ItemAction? busy;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<ItemDetailsViewModel>();
    final canEdit = const {
      ItemStatus.draft,
      ItemStatus.active,
      ItemStatus.paused,
      ItemStatus.pendingReview,
    }.contains(item.status);
    return Row(
      children: [
        Expanded(
          child: AppButton(
            label: item.status == ItemStatus.draft ? l10n.continueEditing : l10n.edit,
            icon: Icons.edit_outlined,
            onPressed: canEdit ? onEdit : null,
          ),
        ),
        if (item.status == ItemStatus.active || item.status == ItemStatus.paused) ...[
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: AppButton(
              label: item.status == ItemStatus.active ? l10n.pause : l10n.resume,
              variant: AppButtonVariant.secondary,
              isLoading: busy == ItemAction.pause || busy == ItemAction.resume,
              onPressed: () => viewModel.run(
                item.status == ItemStatus.active ? ItemAction.pause : ItemAction.resume,
              ),
            ),
          ),
        ],
        if (canEdit)
          IconButton(
            tooltip: l10n.delete,
            icon: busy == ItemAction.delete
                ? const FwLoader.small()
                : const Icon(Icons.delete_outline_rounded),
            onPressed: busy != null ? null : () => _confirmDelete(context, viewModel),
          ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, ItemDetailsViewModel viewModel) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.deleteListingTitle),
        content: Text(l10n.deleteListingBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.pop(dialog, true), child: Text(l10n.delete)),
        ],
      ),
    );
    if (confirmed ?? false) await viewModel.run(ItemAction.delete);
  }
}
