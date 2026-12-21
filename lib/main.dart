import 'package:fit_wear/bootstrap.dart';
import 'package:fit_wear/core/config/app_flavor.dart';

/// Default entry point (plain `flutter run --flavor dev`). Same as main_dev.dart.
Future<void> main() => bootstrap(AppFlavor.dev);
