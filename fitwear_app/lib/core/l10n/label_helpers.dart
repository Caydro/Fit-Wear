import 'package:fit_wear/core/l10n/l10n.dart';

/// Shared labels for API enum values used on several screens.
String audienceLabel(AppLocalizations l10n, String audience) => switch (audience) {
  'women' => l10n.audienceWomen,
  'men' => l10n.audienceMen,
  'unisex' => l10n.audienceUnisex,
  'girls' => l10n.audienceGirls,
  'boys' => l10n.audienceBoys,
  'baby' => l10n.audienceBaby,
  _ => audience,
};
