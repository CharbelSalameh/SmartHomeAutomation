import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/weather_service.dart';
import '../providers/user_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';

class WeatherWidget extends StatefulWidget {
  /// A widget that displays the current weather for the user's location.
  ///
  /// Automatically fetches the user's city from their address and preference for temperature unit.
  /// Displays an icon and temperature.
  const WeatherWidget({super.key});

  @override
  State<WeatherWidget> createState() => _WeatherWidgetState();
}

class _WeatherWidgetState extends State<WeatherWidget> {
  final WeatherService _weatherService = WeatherService();
  double? _temperature;
  String? _iconCode;
  String? _cityName;
  bool _isLoading = false;
  String? _error;
  bool _isCelsius = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _checkAndLoadWeather();
  }

  Future<void> _checkAndLoadWeather() async {
    final userProvider = Provider.of<UserProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final settingsProvider = Provider.of<SettingsProvider>(context);

    final currentUser = userProvider.currentUser ?? authProvider.currentUser;
    if (currentUser == null) return;

    // Resolve city
    String? city;
    if (currentUser.addresses.isNotEmpty) {
      final currentAddress = currentUser.addresses.firstWhere(
        (a) =>
            a.id ==
            (currentUser.currentAddressId ?? currentUser.addresses.first.id),
        orElse: () => currentUser.addresses.first,
      );
      city = currentAddress.city;
    }

    // Resolve unit
    // Default to celsius if settings not loaded or null
    final isCelsius =
        settingsProvider.temperatureUnit.toLowerCase() == 'celsius';

    if (city == null || city.isEmpty || city == 'Unknown') {
      if (mounted) {
        setState(() {
          _error = 'No city available';
          _isLoading = false;
        });
      }
      return;
    }

    // Only reload if city or unit changed
    if (city == _cityName &&
        isCelsius == _isCelsius &&
        _temperature != null &&
        _error == null) {
      return;
    }

    _loadWeather(city, isCelsius);
  }

  Future<void> _loadWeather(String city, bool isCelsius) async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _cityName = city;
      _isCelsius = isCelsius;
      _error = null;
    });

    try {
      final data = await _weatherService.getWeather(city, isCelsius);
      if (!mounted) return;
      setState(() {
        _temperature = (data['main']['temp'] as num).toDouble();
        _iconCode = data['weather'][0]['icon'];
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error fetching weather: $e');
      String errorMessage = 'Error';
      final err = e.toString();
      if (err.contains('Invalid API Key')) errorMessage = 'Invalid API Key';
      if (err.contains('City not found')) errorMessage = 'City not found';
      if (mounted) {
        setState(() {
          _error = errorMessage;
          _isLoading = false;
        });
      }
    }
  }

  IconData _getWeatherIcon(String? code) {
    if (code == null) return Icons.wb_sunny;
    switch (code) {
      case '01d':
      case '01n':
        return Icons.wb_sunny;
      case '02d':
      case '02n':
        return Icons.wb_cloudy; // Few clouds
      case '03d':
      case '03n':
        return Icons.cloud; // Scattered clouds
      case '04d':
      case '04n':
        return Icons.cloud_queue; // Broken clouds
      case '09d':
      case '09n':
        return Icons.grain; // Shower rain
      case '10d':
      case '10n':
        return Icons.beach_access; // Rain
      case '11d':
      case '11n':
        return Icons.flash_on; // Thunderstorm
      case '13d':
      case '13n':
        return Icons.ac_unit; // Snow
      case '50d':
      case '50n':
        return Icons.foggy; // Mist
      default:
        return Icons.wb_sunny;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      );
    }
    if (_error != null) {
      return Tooltip(
        message: _error ?? 'Error loading weather',
        child: const Icon(Icons.cloud_off, color: Colors.white, size: 20),
      );
    }
    if (_temperature == null) return const SizedBox.shrink();

    final unitSymbol = _isCelsius ? '°C' : '°F';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_cityName != null) ...[
          Text(
            _cityName!,
            style: const TextStyle(
                color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(width: 8),
        ],
        Icon(_getWeatherIcon(_iconCode), color: Colors.white, size: 20),
        const SizedBox(width: 4),
        Text(
          '${_temperature!.round()}$unitSymbol',
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ],
    );
  }
}
