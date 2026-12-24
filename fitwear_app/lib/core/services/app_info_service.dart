import 'dart:io' show Platform;

import 'package:injectable/injectable.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Installed app version and platform, used for the force-update check.
abstract interface class AppInfoService {
  Future<String> version();
  String get platformKey;
}

/// Reads the version from the installed app.
@LazySingleton(as: AppInfoService)
class PackageInfoService implements AppInfoService {
  @override
  Future<String> version() async => (await PackageInfo.fromPlatform()).version;

  @override
  String get platformKey => Platform.isIOS ? 'ios' : 'android';
}
