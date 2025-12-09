// utils/constants.dart
/// Holds application-wide constant values.
///
/// Includes supported languages, country codes, device icons, validation patterns,
/// and application metadata.
class AppConstants {
  // Supported languages
  static const List<String> supportedLanguages = ['en', 'ar'];
  static const List<String> supportedLanguageNames = ['English', 'Arabic'];

  // Country codes with names
  static const Map<String, String> countryCodes = {
    '+1': 'United States',
    '+44': 'United Kingdom',
    '+961': 'Lebanon',
    '+33': 'France',
    '+49': 'Germany',
    '+39': 'Italy',
    '+34': 'Spain',
    '+81': 'Japan',
    '+86': 'China',
    '+91': 'India',
    '+971': 'UAE',
    '+966': 'Saudi Arabia',
  };

  // Device types with icons
  static const Map<String, String> deviceIcons = {
    'Light': '💡',
    'Thermostat': '🌡️',
    'Security Camera': '📷',
    'Smart Plug': '🔌',
    'Door Lock': '🔒',
    'Sensor': '📡',
    'Speaker': '🔊',
    'TV': '📺',
    'Other': '⚙️',
  };

  // Validation patterns
  static final emailPattern = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  static final phonePattern = RegExp(r'^[0-9]{7,15}$');
  static final usernamePattern = RegExp(r'^[a-zA-Z0-9_]{3,20}$');

  // App info
  static const String appName = 'Smart Home Automation';

  /// The official email address for user support.
  static const String supportEmail = 'csalameh131@gmail.com';

  /// The current version string of the application.
  static const String appVersion = '1.0.0';
}

/// Defines standardized Firestore collection and document paths.
class FirestorePaths {
  /// Path to a specific user document.
  static String user(String userId) => 'users/$userId';

  /// Path to a user's devices collection.
  static String userDevices(String userId) => 'users/$userId/devices';

  /// Path to a specific device document.
  static String device(String userId, String deviceId) =>
      'users/$userId/devices/$deviceId';
}

/// Defines standardized Firebase Storage paths.
class StoragePaths {
  /// Path to a user's profile picture.
  static String profilePicture(String userId) => 'profile_pictures/$userId.jpg';

  /// Path to a specific device image.
  static String deviceImage(String userId, String imageId) =>
      'device_images/$userId/$imageId';
}
