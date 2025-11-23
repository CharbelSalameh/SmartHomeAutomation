// utils/constants.dart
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
  static const String supportEmail = 'csalameh131@gmail.com';
  static const String appVersion = '1.0.0';
}

class FirestorePaths {
  static String user(String userId) => 'users/$userId';
  static String userDevices(String userId) => 'users/$userId/devices';
  static String device(String userId, String deviceId) =>
      'users/$userId/devices/$deviceId';
}

class StoragePaths {
  static String profilePicture(String userId) => 'profile_pictures/$userId.jpg';
  static String deviceImage(String userId, String imageId) =>
      'device_images/$userId/$imageId';
}
