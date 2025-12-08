import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smarthomeautomation/services/shared_preferences_service.dart';

void main() {
  group('SharedPreferencesService Tests', () {
    late SharedPreferencesService service;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      service = SharedPreferencesService();
      await service.init();
    });

    test('Theme Persistence', () async {
      expect(await service.getThemePreference(), false); // Default

      await service.setThemePreference(true);
      expect(await service.getThemePreference(), true);

      await service.setThemePreference(false);
      expect(await service.getThemePreference(), false);
    });

    test('Language Persistence', () async {
      expect(await service.getLanguagePreference(), null); // Default

      await service.setLanguagePreference('ar');
      expect(await service.getLanguagePreference(), 'ar');

      await service.setLanguagePreference('en');
      expect(await service.getLanguagePreference(), 'en');
    });

    test('System Theme Persistence', () async {
      expect(await service.getUseSystemThemePreference(), null);

      await service.setUseSystemThemePreference(false);
      expect(await service.getUseSystemThemePreference(), false);
    });
  });
}
