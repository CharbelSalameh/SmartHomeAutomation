// providers/settings_provider.dart
import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../services/firestore_service.dart';

/// Manages user application settings.
///
/// Handles:
/// - Loading/Saving settings to Firestore.
/// - Updating notification, unit, and privacy preferences.
class SettingsProvider with ChangeNotifier {
  SettingsProvider(this._firestoreService);

  final FirestoreService _firestoreService;
  AppSettings? _settings;
  bool _isLoading = false;

  AppSettings? get settings => _settings;
  bool get isLoading => _isLoading;

  /// Loads settings for a specific user from Firestore.
  ///
  /// [userId]: The ID of the user.
  /// If no settings exist, default settings are created and saved.
  Future<void> loadSettings(String userId) async {
    _setLoading(true);
    try {
      // Try to load from Firestore first
      _settings = await _firestoreService.getSettings(userId);

      // If no settings exist in Firestore, create default ones
      if (_settings == null) {
        _settings = AppSettings.defaultSettings(userId);
        await _firestoreService.saveSettings(_settings!);
      }

      notifyListeners();
    } catch (e) {
      // Fallback to default settings if there's an error
      _settings = AppSettings.defaultSettings(userId);
      notifyListeners();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Updates notification preferences.
  Future<void> updateNotificationSettings({
    bool? pushNotifications,
    bool? emailNotifications,
    bool? smsNotifications,
  }) async {
    if (_settings == null) return;

    _setLoading(true);
    try {
      _settings = _settings!.copyWith(
        pushNotifications: pushNotifications,
        emailNotifications: emailNotifications,
        smsNotifications: smsNotifications,
      );

      await _firestoreService.saveSettings(_settings!);
      notifyListeners();
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Updates unit and format preferences (temperature, distance, date/time).
  Future<void> updateUnitPreferences({
    String? temperatureUnit,
    String? distanceUnit,
    String? timeFormat,
    String? dateFormat,
  }) async {
    if (_settings == null) return;

    _setLoading(true);
    try {
      _settings = _settings!.copyWith(
        temperatureUnit: temperatureUnit,
        distanceUnit: distanceUnit,
        timeFormat: timeFormat,
        dateFormat: dateFormat,
      );

      await _firestoreService.saveSettings(_settings!);
      notifyListeners();
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Updates privacy-related settings.
  Future<void> updatePrivacySettings({
    bool? dataUsageTracking,
    bool? crashReporting,
    bool? analyticsEnabled,
    bool? locationServices,
  }) async {
    if (_settings == null) return;

    _setLoading(true);
    try {
      _settings = _settings!.copyWith(
        dataUsageTracking: dataUsageTracking,
        crashReporting: crashReporting,
        analyticsEnabled: analyticsEnabled,
        locationServices: locationServices,
      );

      await _firestoreService.saveSettings(_settings!);
      notifyListeners();
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Updates backup configuration.
  Future<void> updateBackupSettings({
    bool? autoBackup,
    int? backupFrequency,
  }) async {
    if (_settings == null) return;

    _setLoading(true);
    try {
      _settings = _settings!.copyWith(
        autoBackup: autoBackup,
        backupFrequency: backupFrequency,
      );

      await _firestoreService.saveSettings(_settings!);
      notifyListeners();
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Updates connectivity preferences.
  Future<void> updateConnectionSettings({
    bool? bluetoothAutoConnect,
    bool? wifiAutoConnect,
  }) async {
    if (_settings == null) return;

    _setLoading(true);
    try {
      _settings = _settings!.copyWith(
        bluetoothAutoConnect: bluetoothAutoConnect,
        wifiAutoConnect: wifiAutoConnect,
      );

      await _firestoreService.saveSettings(_settings!);
      notifyListeners();
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Resets all settings to their default values.
  Future<void> resetToDefaults(String userId) async {
    _setLoading(true);
    try {
      _settings = AppSettings.defaultSettings(userId);
      await _firestoreService.saveSettings(_settings!);
      notifyListeners();
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Helper methods to quickly access common settings
  bool get pushNotificationsEnabled => _settings?.pushNotifications ?? true;
  bool get emailNotificationsEnabled => _settings?.emailNotifications ?? true;
  String get temperatureUnit => _settings?.temperatureUnit ?? 'celsius';
  String get distanceUnit => _settings?.distanceUnit ?? 'metric';
  String get timeFormat => _settings?.timeFormat ?? '24h';
}
