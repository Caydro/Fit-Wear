import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/safety/safety.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockSafety extends Mock implements SafetyRepository;

const _member = SellerSummary(
  id: 'u2',
  name: 'Nour',
  isPhoneVerified: true,
  isIdVerified: false,
  ratingAvg: 0,
  ratingCount: 0,
  completedDeals: 0,
);

void main() {
  test('owners are told why an item is held or hidden', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));

    expect(moderationText(l10n, ItemStatus.active, null), isNull);
    expect(moderationText(l10n, ItemStatus.pendingReview, 'banned_words'), contains('checking'));
    expect(moderationText(l10n, ItemStatus.hidden, 'reported'), contains('reported'));
    expect(moderationText(l10n, ItemStatus.hidden, 'Stock photo'), contains('Stock photo'));
  });

  test('unblocking removes at once and comes back if the server refuses', () async {
    final safety = _MockSafety();
    when(safety.blocked).thenAnswer((_) async => const Ok([_member]));
    when(() => safety.unblock('u2')).thenAnswer((_) async => const Err(NetworkFailure()));
    final vm = BlockedViewModel(safety);

    await vm.load();
    expect(vm.state.members, [_member]);
    await vm.unblock(_member);
    expect(vm.state.members, [_member]);
    expect(vm.state.failure, isA<NetworkFailure>());
    await vm.close();
  });
}
