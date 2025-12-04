import 'package:flutter_test/flutter_test.dart';
import 'package:smarthomeautomation/services/weather_service.dart';

void main() {
  test('WeatherService instantiation', () {
    final service = WeatherService();
    expect(service, isNotNull);
  });
}
