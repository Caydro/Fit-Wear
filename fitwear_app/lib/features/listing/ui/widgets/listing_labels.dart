import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/utils/money_format.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';

String conditionLabel(AppLocalizations l10n, ItemCondition condition) => switch (condition) {
  ItemCondition.newWithTags => l10n.conditionNewWithTags,
  ItemCondition.newWithoutTags => l10n.conditionNewWithoutTags,
  ItemCondition.likeNew => l10n.conditionLikeNew,
  ItemCondition.good => l10n.conditionGood,
  ItemCondition.fair => l10n.conditionFair,
};

String conditionHelp(AppLocalizations l10n, ItemCondition condition) => switch (condition) {
  ItemCondition.newWithTags => l10n.conditionNewWithTagsHelp,
  ItemCondition.newWithoutTags => l10n.conditionNewWithoutTagsHelp,
  ItemCondition.likeNew => l10n.conditionLikeNewHelp,
  ItemCondition.good => l10n.conditionGoodHelp,
  ItemCondition.fair => l10n.conditionFairHelp,
};

String dealTypeLabel(AppLocalizations l10n, DealType type) => switch (type) {
  DealType.exchange => l10n.dealExchange,
  DealType.sell => l10n.dealSell,
  DealType.exchangeOrSell => l10n.dealExchangeOrSell,
  DealType.giveAway => l10n.dealGiveAway,
};

String dealTypeHelp(AppLocalizations l10n, DealType type) => switch (type) {
  DealType.exchange => l10n.dealExchangeHelp,
  DealType.sell => l10n.dealSellHelp,
  DealType.exchangeOrSell => l10n.dealExchangeOrSellHelp,
  DealType.giveAway => l10n.dealGiveAwayHelp,
};

String statusLabel(AppLocalizations l10n, ItemStatus status) => switch (status) {
  ItemStatus.draft => l10n.statusDraft,
  ItemStatus.pendingReview => l10n.statusPendingReview,
  ItemStatus.active => l10n.statusActive,
  ItemStatus.paused => l10n.statusPaused,
  ItemStatus.reserved => l10n.statusReserved,
  ItemStatus.sold => l10n.statusSold,
  ItemStatus.exchanged => l10n.statusExchanged,
  ItemStatus.givenAway => l10n.statusGivenAway,
  ItemStatus.hidden => l10n.statusHidden,
};

/// "EGP 450", "Exchange", "Free" or "EGP 450 · or exchange".
String priceLabel(AppLocalizations l10n, String languageCode, DealType? type, Money? price) {
  final amount = price == null
      ? null
      : formatMoney(price.amountMinor, price.currency, languageCode);
  return switch (type) {
    DealType.exchange => l10n.dealExchange,
    DealType.giveAway => l10n.priceFree,
    DealType.exchangeOrSell when amount != null => l10n.priceOrExchange(amount),
    _ => amount ?? '',
  };
}
