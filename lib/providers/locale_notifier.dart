// providers/locale_notifier.dart
import 'package:flutter/material.dart';
import '../services/shared_preferences_service.dart';

/// Manages the application's locale (Language).
///
/// Handles:
/// - Switching languages (English/Arabic).
/// - Persisting language preferences.
/// - Handling RTL/LTR text direction.
class LocaleNotifier with ChangeNotifier {
  final SharedPreferencesService _prefsService;

  Locale? _locale;
  bool _initialized = false;

  LocaleNotifier(this._prefsService) {
    _loadLocalePreference();
  }

  Locale? get locale => _locale;
  bool get isArabic => _locale?.languageCode == 'ar';

  Future<void> _loadLocalePreference() async {
    try {
      final String? languageCode = await _prefsService.getLanguagePreference();

      if (languageCode != null) {
        _locale = Locale(languageCode);
      } else {
        // Default to device locale or English
        _locale = const Locale('en');
      }

      _initialized = true;
      notifyListeners();
    } catch (e) {
      // Fallback to English if there's an error
      _locale = const Locale('en');
      _initialized = true;
      notifyListeners();
    }
  }

  /// Sets the application locale manually.
  ///
  /// [locale]: The new locale to apply (e.g., Locale('en')).
  /// Also saves the preference to `shared_preferences`.
  Future<void> setLocale(Locale locale) async {
    if (!_initialized) return;

    _locale = locale;
    await _prefsService.setLanguagePreference(locale.languageCode);
    notifyListeners();
  }

  /// Toggles between English ('en') and Arabic ('ar').
  Future<void> toggleLanguage() async {
    if (!_initialized) return;

    if (_locale?.languageCode == 'en') {
      await setLocale(const Locale('ar')); // Switch to Arabic
    } else {
      await setLocale(const Locale('en')); // Switch to English
    }
  }

  /// Resets the locale to the system's default.
  Future<void> resetToSystem() async {
    if (!_initialized) return;

    // Get system locale
    final systemLocale = WidgetsBinding.instance.platformDispatcher.locale;
    await setLocale(systemLocale);
  }

  /// Returns a human-readable name for the current language.
  String getLanguageName() {
    switch (_locale?.languageCode) {
      case 'en':
        return 'English';
      case 'ar':
        return 'العربية';
      default:
        return 'English';
    }
  }

  /// Returns the text direction (LTR or RTL) for the current locale.
  TextDirection get textDirection {
    return _locale?.languageCode == 'ar'
        ? TextDirection.rtl
        : TextDirection.ltr;
  }

  bool isRTL() {
    return textDirection == TextDirection.rtl;
  }

  // Helper method to get localized strings based on current locale
  /// Helper method to retrieve a localized string from a map.
  ///
  /// [localizedStrings]: Map with keys as language codes ('en', 'ar').
  String getLocalizedString(Map<String, String> localizedStrings) {
    final currentLang = _locale?.languageCode ?? 'en';
    return localizedStrings[currentLang] ?? localizedStrings['en'] ?? '';
  }
}
