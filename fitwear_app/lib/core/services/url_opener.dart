import 'package:injectable/injectable.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens links outside the app (store pages, legal pages). Wraps url_launcher.
abstract interface class UrlOpener {
  Future<bool> openExternal(Uri uri);

  /// Opens [uri] in a browser tab inside the app (payment checkout, receipts).
  Future<bool> openInApp(Uri uri);
}

/// Opens links with the phone's browser or the app that owns them.
@LazySingleton(as: UrlOpener)
class UrlLauncherOpener implements UrlOpener {
  @override
  Future<bool> openExternal(Uri uri) => launchUrl(uri, mode: LaunchMode.externalApplication);

  @override
  Future<bool> openInApp(Uri uri) => launchUrl(uri, mode: LaunchMode.inAppBrowserView);
}
