// providers/theme_notifier.dart
import 'package:flutter/material.dart';
import '../services/shared_preferences_service.dart';

/// Manages the application's visual theme (Light/Dark/System).
///
/// Handles:
/// - Toggling between Light and Dark modes.
/// - Persisting theme preferences.
/// - Respecting system-wide theme settings.
class ThemeNotifier with ChangeNotifier {
  final SharedPreferencesService _prefsService;

  ThemeMode _themeMode = ThemeMode.system;
  bool _isDarkMode = false;
  bool _initialized = false;
  bool _useSystemTheme = true;

  ThemeNotifier(this._prefsService) {
    _loadThemePreference();
  }

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _isDarkMode;
  bool get useSystemTheme => _useSystemTheme;

  Future<void> _loadThemePreference() async {
    try {
      final isDark = await _prefsService.getThemePreference();
      final useSystem = await _prefsService.getUseSystemThemePreference();

      setState(() {
        _isDarkMode = isDark;
        _useSystemTheme = useSystem ?? true;
        _themeMode = _useSystemTheme
            ? ThemeMode.system
            : (_isDarkMode ? ThemeMode.dark : ThemeMode.light);
      });

      _initialized = true;
      notifyListeners();
    } catch (e) {
      // Fallback to system theme if there's an error
      _themeMode = ThemeMode.system;
      _useSystemTheme = true;
      _initialized = true;
      notifyListeners();
    }
  }

  /// Toggles the current theme mode.
  ///
  /// If in system mode, switches to manual Dark Mode.
  /// If in manual mode, toggles between Light and Dark.
  Future<void> toggleTheme() async {
    if (!_initialized) return;

    if (_useSystemTheme) {
      // If currently using system theme, switch to manual dark mode
      await setUseSystemTheme(false);
      await setTheme(true); // Default to dark when switching from system
    } else {
      // If manual mode, toggle between light and dark
      await setTheme(!_isDarkMode);
    }
  }

  /// Manually sets the theme to Light or Dark.
  ///
  /// Disables system theme preference.
  /// [isDark]: `true` for Dark, `false` for Light.
  Future<void> setTheme(bool isDark) async {
    if (!_initialized) return;

    setState(() {
      _isDarkMode = isDark;
      _useSystemTheme = false;
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });

    await _prefsService.setThemePreference(_isDarkMode);
    await _prefsService.setUseSystemThemePreference(_useSystemTheme);
    notifyListeners();
  }

  /// Enables or disables following the system theme.
  Future<void> setUseSystemTheme(bool useSystem) async {
    if (!_initialized) return;

    setState(() {
      _useSystemTheme = useSystem;
      if (useSystem) {
        _themeMode = ThemeMode.system;
      } else {
        _themeMode = _isDarkMode ? ThemeMode.dark : ThemeMode.light;
      }
    });

    await _prefsService.setUseSystemThemePreference(_useSystemTheme);
    notifyListeners();
  }

  /// Resets theme settings to follow the system default.
  Future<void> resetToSystemTheme() async {
    await setUseSystemTheme(true);
  }

  /// Returns a human-readable name for the current theme.
  String getThemeName() {
    if (_useSystemTheme) {
      return 'System Default';
    } else {
      return _isDarkMode ? 'Dark' : 'Light';
    }
  }

  void setState(void Function() fn) {
    fn();
    if (_initialized) {
      notifyListeners();
    }
  }

  // Method to get current theme data based on brightness
  /// Returns the [ThemeData] corresponding to the current state.
  ///
  /// Handles Light, Dark, and System modes.
  ThemeData getTheme(BuildContext context) {
    final brightness = _getBrightness(context);
    return brightness == Brightness.dark
        ? _buildDarkTheme()
        : _buildLightTheme();
  }

  ThemeData darkTheme(BuildContext context) {
    return _buildDarkTheme();
  }

  Brightness _getBrightness(BuildContext context) {
    if (_themeMode == ThemeMode.system) {
      return MediaQuery.platformBrightnessOf(context);
    }
    return _themeMode == ThemeMode.dark ? Brightness.dark : Brightness.light;
  }

  ThemeData _buildLightTheme() {
    return ThemeData(
      primarySwatch: Colors.deepPurple,
      brightness: Brightness.light,
      useMaterial3: true,
      fontFamily: 'Inter',
      colorScheme: const ColorScheme.light(
        primary: Colors.deepPurple,
        secondary: Colors.amber,
        surface: Colors.white,
        onSurface: Color(0xFF212529),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade400),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade400),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      buttonTheme: ButtonThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: Colors.deepPurple,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData(
      primarySwatch: Colors.deepPurple,
      brightness: Brightness.dark,
      useMaterial3: true,
      fontFamily: 'Inter',
      colorScheme: const ColorScheme.dark(
        primary: Colors.deepPurple,
        secondary: Colors.amber,
        surface: Color(0xFF1E1E1E),
        onSurface: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1E1E1E),
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(8),
        color: const Color(0xFF2D2D2D),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade700),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade700),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
        ),
        filled: true,
        fillColor: const Color(0xFF2D2D2D),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      buttonTheme: ButtonThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: Colors.deepPurple,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF1E1E1E),
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        backgroundColor: const Color(0xFF2D2D2D),
      ),
    );
  }
}
