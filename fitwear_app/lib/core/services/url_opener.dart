import 'package:injectable/injectable.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens links outside the app (store pages, legal pages). Wraps url_launcher.
abstract interface class UrlOpener {
  Future<bool> openExternal(Uri uri);
}

@LazySingleton(as: UrlOpener)
class UrlLauncherOpener implements UrlOpener {
  @override
  Future<bool> openExternal(Uri uri) => launchUrl(uri, mode: LaunchMode.externalApplication);
}
