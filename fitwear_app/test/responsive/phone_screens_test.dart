import 'app_harness.dart';
import 'screen_checks.dart';

void main() => checkScreens(const [
  (Device.smallPhone, 'en', 1),
  (Device.smallPhone, 'ar', 1),
  (Device.phone, 'ar', 1),
]);
