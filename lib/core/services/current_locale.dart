import 'package:injectable/injectable.dart';

/// The language the app is showing right now, read by the network layer for
/// Accept-Language. Updated by AppPreferencesViewModel.
@lazySingleton
class CurrentLocale {
  String languageCode = 'ar';
}
