// flavors/flavor_config.dart
class FlavorConfig {
  static late String flavorName;
  static late String appName;
  static late String apiBaseUrl;
  static late bool enableLogging;

  static void setup({
    required String flavor,
    required String name,
    required String baseUrl,
    required bool logging,
  }) {
    flavorName = flavor;
    appName = name;
    apiBaseUrl = baseUrl;
    enableLogging = logging;
  }
}

enum AppFlavor {
  development,
  staging,
  production,
}
