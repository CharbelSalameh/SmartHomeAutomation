// services/shared_preferences_service.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// Service responsible for persisting local user data using SharedPreferences.
///
/// Handles storage of:
/// - Theme and Language preferences
/// - User session data (token/profile)
/// - Application settings
/// - Caches for offline access
class SharedPreferencesService {
  // Keys
  static const String _themeKey = 'is_dark_theme';
  static const String _systemThemeKey = 'use_system_theme';
  static const String _languageKey = 'language_code';
  static const String _firstTimeKey = 'is_first_time';
  static const String _userSessionKey = 'user_session';
  static const String _appSettingsKey = 'app_settings';
  static const String _notificationSettingsKey = 'notification_settings';
  static const String _unitPreferencesKey = 'unit_preferences';
  static const String _lastBackupKey = 'last_backup_time';
  static const String _cachedUserDataKey = 'cached_user_data';
  static const String _cachedDevicesKey = 'cached_devices';
  static const String _loginAttemptsKey = 'login_attempts';
  static const String _lastLoginKey = 'last_login_time';
  static const String _biometricEnabledKey = 'biometric_enabled';
  static const String _appTourCompletedKey = 'app_tour_completed';
  static const String _rememberMeKey = 'remember_me';

  late SharedPreferences _prefs;
  bool _initialized = false;

  /// Initializes the SharedPreferences instance.
  ///
  /// This must be called before accessing any other methods.
  /// Ideally called in `main.dart` before `runApp`.
  Future<void> init() async {
    if (!_initialized) {
      _prefs = await SharedPreferences.getInstance();
      _initialized = true;
    }
  }

  // Ensure initialization before any operation
  Future<void> _ensureInitialized() async {
    if (!_initialized) {
      await init();
    }
  }

  // ========== THEME PREFERENCES ==========

  /// Retrieves the current theme preference.
  ///
  /// Returns `true` for Dark Mode, `false` for Light Mode (default).
  Future<bool> getThemePreference() async {
    await _ensureInitialized();
    return _prefs.getBool(_themeKey) ?? false;
  }

  /// Sets the theme preference.
  ///
  /// [isDark]: `true` for Dark Mode, `false` for Light Mode.
  Future<void> setThemePreference(bool isDark) async {
    await _ensureInitialized();
    await _prefs.setBool(_themeKey, isDark);
  }

  /// Checks if the user prefers to use the system-wide theme setting.
  ///
  /// Returns `true` if enabled, `null` or `false` otherwise.
  Future<bool?> getUseSystemThemePreference() async {
    await _ensureInitialized();
    return _prefs.getBool(_systemThemeKey);
  }

  /// Enables or disables using the system theme.
  ///
  /// [useSystem]: If `true`, the app will follow the OS theme.
  Future<void> setUseSystemThemePreference(bool useSystem) async {
    await _ensureInitialized();
    await _prefs.setBool(_systemThemeKey, useSystem);
  }

  // ========== LANGUAGE PREFERENCES ==========

  /// Retrieves the saved language code (e.g., 'en', 'ar').
  Future<String?> getLanguagePreference() async {
    await _ensureInitialized();
    return _prefs.getString(_languageKey);
  }

  /// Sets the application language.
  ///
  /// [languageCode]: The ISO 639-1 language code.
  Future<void> setLanguagePreference(String languageCode) async {
    await _ensureInitialized();
    await _prefs.setString(_languageKey, languageCode);
  }

  // ========== FIRST TIME USER ==========

  /// Checks if this is the first time the user is opening the app.
  ///
  /// Returns `true` by default until set to `false`.
  Future<bool> isFirstTime() async {
    await _ensureInitialized();
    return _prefs.getBool(_firstTimeKey) ?? true;
  }

  /// Updates the first-time user flag.
  ///
  /// Set to `false` after the onboarding flow is completed.
  Future<void> setFirstTime(bool isFirstTime) async {
    await _ensureInitialized();
    await _prefs.setBool(_firstTimeKey, isFirstTime);
  }

  // ========== USER SESSION MANAGEMENT ==========

  /// Saves encrypted user session data locally.
  ///
  /// [session]: Map containing session details.
  Future<void> saveUserSession(Map<String, dynamic> session) async {
    await _ensureInitialized();
    final encryptedSession =
        _encryptData(jsonEncode(session)); // Basic encryption
    await _prefs.setString(_userSessionKey, encryptedSession);
  }

  /// Retrieves and decrypts the stored user session.
  ///
  /// Returns the session Map if valid, or `null` if not found or decryption fails.
  Future<Map<String, dynamic>?> getUserSession() async {
    await _ensureInitialized();
    final sessionString = _prefs.getString(_userSessionKey);
    if (sessionString != null) {
      try {
        final decrypted = _decryptData(sessionString);
        return jsonDecode(decrypted) as Map<String, dynamic>;
      } catch (e) {
        await clearUserSession();
        return null;
      }
    }
    return null;
  }

  /// Clears the stored user session (logout).
  Future<void> clearUserSession() async {
    await _ensureInitialized();
    await _prefs.remove(_userSessionKey);
  }

  // ========== APP SETTINGS ==========

  Future<void> saveAppSettings(Map<String, dynamic> settings) async {
    await _ensureInitialized();
    await _prefs.setString(_appSettingsKey, jsonEncode(settings));
  }

  Future<Map<String, dynamic>> getAppSettings() async {
    await _ensureInitialized();
    final settingsString = _prefs.getString(_appSettingsKey);
    if (settingsString != null) {
      try {
        return jsonDecode(settingsString) as Map<String, dynamic>;
      } catch (e) {
        await _prefs.remove(_appSettingsKey);
      }
    }
    return {};
  }

  // ========== NOTIFICATION SETTINGS ==========

  Future<void> saveNotificationSettings(Map<String, dynamic> settings) async {
    await _ensureInitialized();
    await _prefs.setString(_notificationSettingsKey, jsonEncode(settings));
  }

  Future<Map<String, dynamic>> getNotificationSettings() async {
    await _ensureInitialized();
    final settingsString = _prefs.getString(_notificationSettingsKey);
    if (settingsString != null) {
      try {
        return jsonDecode(settingsString) as Map<String, dynamic>;
      } catch (e) {
        await _prefs.remove(_notificationSettingsKey);
      }
    }
    return {
      'pushNotifications': true,
      'emailNotifications': true,
      'smsNotifications': false,
      'soundEnabled': true,
      'vibrationEnabled': true,
    };
  }

  // ========== UNIT PREFERENCES ==========

  Future<void> saveUnitPreferences(Map<String, dynamic> preferences) async {
    await _ensureInitialized();
    await _prefs.setString(_unitPreferencesKey, jsonEncode(preferences));
  }

  Future<Map<String, dynamic>> getUnitPreferences() async {
    await _ensureInitialized();
    final preferencesString = _prefs.getString(_unitPreferencesKey);
    if (preferencesString != null) {
      try {
        return jsonDecode(preferencesString) as Map<String, dynamic>;
      } catch (e) {
        await _prefs.remove(_unitPreferencesKey);
      }
    }
    return {
      'temperatureUnit': 'celsius',
      'distanceUnit': 'metric',
      'timeFormat': '24h',
      'dateFormat': 'dd/mm/yyyy',
    };
  }

  // ========== BACKUP & CACHE ==========

  Future<void> setLastBackupTime(DateTime time) async {
    await _ensureInitialized();
    await _prefs.setString(_lastBackupKey, time.toIso8601String());
  }

  Future<DateTime?> getLastBackupTime() async {
    await _ensureInitialized();
    final timeString = _prefs.getString(_lastBackupKey);
    if (timeString != null) {
      return DateTime.parse(timeString);
    }
    return null;
  }

  Future<void> cacheUserData(Map<String, dynamic> userData) async {
    await _ensureInitialized();
    await _prefs.setString(_cachedUserDataKey, jsonEncode(userData));
  }

  Future<Map<String, dynamic>?> getCachedUserData() async {
    await _ensureInitialized();
    final userDataString = _prefs.getString(_cachedUserDataKey);
    if (userDataString != null) {
      try {
        return jsonDecode(userDataString) as Map<String, dynamic>;
      } catch (e) {
        await _prefs.remove(_cachedUserDataKey);
      }
    }
    return null;
  }

  Future<void> cacheDevices(List<Map<String, dynamic>> devices) async {
    await _ensureInitialized();
    await _prefs.setString(_cachedDevicesKey, jsonEncode(devices));
  }

  /// Retrieves cached device list.
  ///
  /// Returns `null` if no cache exists or parsing fails.
  Future<List<Map<String, dynamic>>?> getCachedDevices() async {
    await _ensureInitialized();
    final devicesString = _prefs.getString(_cachedDevicesKey);
    if (devicesString != null) {
      try {
        final List<dynamic> devicesList = jsonDecode(devicesString);
        return devicesList.cast<Map<String, dynamic>>();
      } catch (e) {
        await _prefs.remove(_cachedDevicesKey);
      }
    }
    return null;
  }

  // ========== REMEMBER ME ==========

  Future<bool> getRememberMePreference() async {
    await _ensureInitialized();
    return _prefs.getBool(_rememberMeKey) ?? false;
  }

  Future<void> setRememberMePreference(bool rememberMe) async {
    await _ensureInitialized();
    await _prefs.setBool(_rememberMeKey, rememberMe);
  }

  // ========== SECURITY & LOGIN ==========

  Future<int> getLoginAttempts() async {
    await _ensureInitialized();
    return _prefs.getInt(_loginAttemptsKey) ?? 0;
  }

  Future<void> setLoginAttempts(int attempts) async {
    await _ensureInitialized();
    await _prefs.setInt(_loginAttemptsKey, attempts);
  }

  Future<void> incrementLoginAttempts() async {
    await _ensureInitialized();
    final attempts = await getLoginAttempts();
    await setLoginAttempts(attempts + 1);
  }

  Future<void> resetLoginAttempts() async {
    await _ensureInitialized();
    await _prefs.remove(_loginAttemptsKey);
  }

  Future<void> setLastLoginTime(DateTime time) async {
    await _ensureInitialized();
    await _prefs.setString(_lastLoginKey, time.toIso8601String());
  }

  Future<DateTime?> getLastLoginTime() async {
    await _ensureInitialized();
    final timeString = _prefs.getString(_lastLoginKey);
    if (timeString != null) {
      return DateTime.parse(timeString);
    }
    return null;
  }

  // ========== BIOMETRIC AUTH ==========

  Future<bool> isBiometricEnabled() async {
    await _ensureInitialized();
    return _prefs.getBool(_biometricEnabledKey) ?? false;
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await _ensureInitialized();
    await _prefs.setBool(_biometricEnabledKey, enabled);
  }

  // ========== APP TOUR ==========

  Future<bool> isAppTourCompleted() async {
    await _ensureInitialized();
    return _prefs.getBool(_appTourCompletedKey) ?? false;
  }

  Future<void> setAppTourCompleted(bool completed) async {
    await _ensureInitialized();
    await _prefs.setBool(_appTourCompletedKey, completed);
  }

  // ========== GENERIC METHODS ==========

  Future<void> setString(String key, String value) async {
    await _ensureInitialized();
    await _prefs.setString(key, value);
  }

  Future<String?> getString(String key) async {
    await _ensureInitialized();
    return _prefs.getString(key);
  }

  Future<void> setInt(String key, int value) async {
    await _ensureInitialized();
    await _prefs.setInt(key, value);
  }

  Future<int?> getInt(String key) async {
    await _ensureInitialized();
    return _prefs.getInt(key);
  }

  Future<void> setBool(String key, bool value) async {
    await _ensureInitialized();
    await _prefs.setBool(key, value);
  }

  Future<bool?> getBool(String key) async {
    await _ensureInitialized();
    return _prefs.getBool(key);
  }

  Future<void> setDouble(String key, double value) async {
    await _ensureInitialized();
    await _prefs.setDouble(key, value);
  }

  Future<double?> getDouble(String key) async {
    await _ensureInitialized();
    return _prefs.getDouble(key);
  }

  Future<void> setStringList(String key, List<String> value) async {
    await _ensureInitialized();
    await _prefs.setStringList(key, value);
  }

  Future<List<String>?> getStringList(String key) async {
    await _ensureInitialized();
    return _prefs.getStringList(key);
  }

  Future<bool> containsKey(String key) async {
    await _ensureInitialized();
    return _prefs.containsKey(key);
  }

  Future<void> remove(String key) async {
    await _ensureInitialized();
    await _prefs.remove(key);
  }

  // ========== CLEAR DATA ==========

  /// Clears all user-specific data (for logout).
  ///
  /// Preserves certain settings like theme, language, and tour completion status
  /// to provide a consistent experience if the user logs back in.
  Future<void> clearUserData() async {
    await _ensureInitialized();

    // Don't clear theme, language, and app settings on logout
    final bool? isDark = _prefs.getBool(_themeKey);
    final bool? useSystem = _prefs.getBool(_systemThemeKey);
    final String? language = _prefs.getString(_languageKey);
    final Map<String, dynamic> appSettings = await getAppSettings();
    final Map<String, dynamic> notificationSettings =
        await getNotificationSettings();
    final Map<String, dynamic> unitPreferences = await getUnitPreferences();
    final bool? biometricEnabled = _prefs.getBool(_biometricEnabledKey);
    final bool? appTourCompleted = _prefs.getBool(_appTourCompletedKey);

    // Clear all preferences
    await _prefs.clear();

    // Restore persistent preferences
    if (isDark != null) await _prefs.setBool(_themeKey, isDark);
    if (useSystem != null) await _prefs.setBool(_systemThemeKey, useSystem);
    if (language != null) await _prefs.setString(_languageKey, language);
    if (appSettings.isNotEmpty) await saveAppSettings(appSettings);
    if (notificationSettings.isNotEmpty) {
      await saveNotificationSettings(notificationSettings);
    }
    if (unitPreferences.isNotEmpty) await saveUnitPreferences(unitPreferences);
    if (biometricEnabled != null) {
      await _prefs.setBool(_biometricEnabledKey, biometricEnabled);
    }
    if (appTourCompleted != null) {
      await _prefs.setBool(_appTourCompletedKey, appTourCompleted);
    }
  }

  /// Clears absolutely all data including settings.
  ///
  /// Use this for "Delete Account" or "Factory Reset" features.
  Future<void> clearAllData() async {
    await _ensureInitialized();
    await _prefs.clear();
  }

  /// Clears temporary cache data such as cached user profile and devices.
  ///
  /// Does not affect persistent settings or session.
  Future<void> clearCache() async {
    await _ensureInitialized();
    await _prefs.remove(_cachedUserDataKey);
    await _prefs.remove(_cachedDevicesKey);
    await _prefs.remove(_lastBackupKey);
  }

  // ========== UTILITY METHODS ==========

  /// Returns a Set of all keys stored in SharedPreferences.
  Future<Set<String>> getAllKeys() async {
    await _ensureInitialized();
    return _prefs.getKeys();
  }

  /// Estimates the total size of data stored in SharedPreferences in bytes.
  Future<int> getStorageSize() async {
    await _ensureInitialized();
    int totalSize = 0;

    for (final key in _prefs.getKeys()) {
      final value = _prefs.get(key);
      if (value is String) {
        totalSize += value.length * 2; // UTF-16, 2 bytes per char
      } else if (value is int) {
        totalSize += 8; // 64-bit integer
      } else if (value is double) {
        totalSize += 8; // 64-bit double
      } else if (value is bool) {
        totalSize += 1; // 1 byte for boolean
      }
    }

    return totalSize;
  }

  // ========== PRIVATE METHODS ==========

  /// Basic encryption for sensitive data (for demonstration purposes)
  /// In a real app, use proper encryption like flutter_secure_storage
  String _encryptData(String data) {
    // This is a very basic obfuscation - NOT SECURE for production
    // Replace with proper encryption in a real app
    final bytes = utf8.encode(data);
    final base64Encoded = base64.encode(bytes);
    return base64Encoded.split('').reversed.join();
  }

  String _decryptData(String encryptedData) {
    // Reverse the basic obfuscation
    try {
      final reversed = encryptedData.split('').reversed.join();
      final bytes = base64.decode(reversed);
      return utf8.decode(bytes);
    } catch (e) {
      throw Exception('Failed to decrypt data');
    }
  }

  // ========== MIGRATION METHODS ==========

  /// Migrate from old version to new version
  Future<void> migrateFromVersion(String oldVersion, String newVersion) async {
    await _ensureInitialized();

    // Example migration logic
    if (oldVersion == '1.0.0' && newVersion == '1.1.0') {
      // Migrate old settings to new format
      final oldSettings = await getAppSettings();
      if (oldSettings.containsKey('old_setting_key')) {
        final newSettings = {
          ...oldSettings,
          'new_setting_key': oldSettings['old_setting_key'],
        };
        newSettings.remove('old_setting_key');
        await saveAppSettings(newSettings);
      }
    }

    // Add more migration logic as needed
  }

  // ========== BACKUP & EXPORT ==========

  /// Exports all stored settings as a JSON string.
  ///
  /// Useful for backup/restore features.
  Future<String> exportAllSettings() async {
    await _ensureInitialized();

    final allData = <String, dynamic>{};

    for (final key in _prefs.getKeys()) {
      final value = _prefs.get(key);
      allData[key] = value;
    }

    return jsonEncode(allData);
  }

  /// Imports settings from a JSON string.
  ///
  /// Merges with existing settings.
  Future<void> importSettings(String jsonData) async {
    await _ensureInitialized();

    try {
      final Map<String, dynamic> data = jsonDecode(jsonData);

      for (final entry in data.entries) {
        final key = entry.key;
        final value = entry.value;

        if (value is String) {
          await _prefs.setString(key, value);
        } else if (value is int) {
          await _prefs.setInt(key, value);
        } else if (value is bool) {
          await _prefs.setBool(key, value);
        } else if (value is double) {
          await _prefs.setDouble(key, value);
        } else if (value is List) {
          await _prefs.setStringList(key, value.cast<String>());
        }
      }
    } catch (e) {
      throw Exception('Failed to import settings: $e');
    }
  }
}
