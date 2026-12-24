import 'package:fit_wear/core/router/app_router.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:flutter_test/flutter_test.dart';

AppUser member({bool complete = true}) => AppUser(
  id: 'u1',
  isPhoneVerified: true,
  isEmailVerified: false,
  hasPassword: false,
  hasAcceptedTerms: complete,
  isProfileComplete: complete,
  locale: 'en',
);

void main() {
  test('guests can browse but member pages send them to sign-in', () {
    expect(authRedirect('/home', null), isNull);
    expect(authRedirect('/profile', null), isNull);
    expect(authRedirect('/profile/settings', null), isNull);
    // The Inbox tab explains itself to guests; sending them away left no way back.
    expect(authRedirect('/deals', null), isNull);
    expect(authRedirect('/deals/d1', null), '/auth');
    expect(authRedirect('/profile/edit', null), '/auth');
    expect(authRedirect('/profile/places/edit', null), '/auth');
    expect(authRedirect('/profile/settings/delete-account', null), '/auth');
  });

  test('the update button only ever leads to a real app store', () {
    expect(isStoreLink(Uri.parse('https://play.google.com/store/apps/details?id=x')), isTrue);
    expect(isStoreLink(Uri.parse('https://apps.apple.com/app/id1')), isTrue);
    for (final fake in [
      'https://evil.example/fitwear.apk',
      'http://play.google.com/store',
      'https://play.google.com.evil.example/',
      'intent://x#Intent;end',
    ]) {
      expect(isStoreLink(Uri.parse(fake)), isFalse, reason: fake);
    }
  });

  test('signed-in members skip the sign-in screens', () {
    expect(authRedirect('/auth', member()), '/profile');
    expect(authRedirect('/auth/phone', member()), '/profile');
  });

  test('an unfinished profile must be completed first', () {
    expect(authRedirect('/auth/code', member(complete: false)), '/auth/complete-profile');
    expect(authRedirect('/profile/edit', member(complete: false)), '/auth/complete-profile');
    expect(authRedirect('/auth/complete-profile', member(complete: false)), isNull);
    expect(authRedirect('/home', member(complete: false)), isNull);
  });
}
