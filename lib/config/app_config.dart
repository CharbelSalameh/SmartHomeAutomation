// config/app_config.dart
/// Global application configuration constants.
///
/// Includes app metadata, support links, settings defaults, feature flags,
/// API keys, and validation limits.
class AppConfig {
  static const String appName = 'Smart Home Automation';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';

  // Support
  static const String supportEmail = 'csalameh131@gmail.com';
  static const String supportWebsite = 'https://yoursupportwebsite.com';
  static const String privacyPolicyUrl = 'https://yourprivacypolicy.com';
  static const String termsOfServiceUrl = 'https://yourtermsofservice.com';

  // App Settings
  static const int autoLogoutDuration = 30; // minutes
  static const int maxLoginAttempts = 5;
  static const bool enableBiometricAuth = true;

  // Feature Flags
  static const bool enableDeviceGroups = true;
  static const bool enableAutomations = false;
  static const bool enableEnergyMonitoring = true;
  static const bool enableVoiceControl = false;

  // API Configuration
  static const String openWeatherMapApiKey = '43a67672ce3990dad37d64115c59237e';
  static const int apiTimeout = 30; // seconds
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB

  // Validation Limits
  static const int minPasswordLength = 6;
  static const int maxUsernameLength = 20;
  static const int minUsernameLength = 3;

  /// Returns `true` if the app is running in debug mode.
  static bool get isDebug {
    bool isDebug = false;
    assert(() {
      isDebug = true;
      return true;
    }());
    return isDebug;
  }
}

/// Flags to enable or disable specific features in the application.
class FeatureFlags {
  static bool get enableAdvancedDeviceControls => true;
  static bool get enableDeviceSharing => false;
  static bool get enableRemoteAccess => true;
  static bool get enableDataExport => true;
  static bool get enableBackupRestore => false;
}
