import 'app_harness.dart';
import 'screen_checks.dart';

void main() => checkScreens(const [
  (Device.tablet, 'en', 1),
  (Device.tablet, 'ar', 1),
  (Device.tabletLandscape, 'ar', 1),
]);
