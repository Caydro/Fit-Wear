/// Build flavors. Each has its own app id, name and API base URL.
enum AppFlavor {
  dev,
  staging,
  prod;

  bool get isProduction => this == AppFlavor.prod;
}

/// Values that differ per flavor. The API base URL can be overridden at build
/// time without code changes:
/// `flutter run --flavor dev -t lib/main_dev.dart --dart-define=API_BASE_URL=http://192.168.1.10:8000/api/v1`
class AppEnvironment {
  const AppEnvironment({required this.flavor, required this.apiBaseUrl});

  factory AppEnvironment.forFlavor(AppFlavor flavor) {
    const override = String.fromEnvironment('API_BASE_URL');
    final defaultUrl = switch (flavor) {
      // 10.0.2.2 is the host machine as seen from the Android emulator.
      AppFlavor.dev => 'http://10.0.2.2:8000/api/v1',
      AppFlavor.staging => 'https://staging-api.fitwear.app/api/v1',
      AppFlavor.prod => 'https://api.fitwear.app/api/v1',
    };
    return AppEnvironment(flavor: flavor, apiBaseUrl: override.isNotEmpty ? override : defaultUrl);
  }

  final AppFlavor flavor;
  final String apiBaseUrl;
}
