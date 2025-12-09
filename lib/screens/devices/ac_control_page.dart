import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/device_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/firestore_service.dart';
import '../../services/weather_service.dart';

/// A dedicated control page for AC devices.
///
/// Allows detailed control of AC settings like temperature, mode (cooling, heating, auto, fan),
/// and fan speed. Integrates with weather data for auto mode.
class ACControlPage extends StatefulWidget {
  final Device device;

  const ACControlPage({super.key, required this.device});

  @override
  State<ACControlPage> createState() => _ACControlPageState();
}

class _ACControlPageState extends State<ACControlPage> {
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final firestoreService =
        Provider.of<FirestoreService>(context, listen: false);
    final userId = authProvider.currentUser!.id;

    return StreamBuilder<Device>(
      stream: firestoreService.getDeviceStream(userId, widget.device.id),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: Text(widget.device.name)),
            body: Center(child: Text('Error: ${snapshot.error}')),
          );
        }
        if (!snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(title: Text(widget.device.name)),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final device = snapshot.data!;
        final settings = device.settings ?? {};

        final isOn = device.isActive;
        final targetTemp = (settings['targetTemp'] as num?)?.toDouble() ?? 24.0;
        final currentTemp =
            (settings['currentTemp'] as num?)?.toDouble() ?? targetTemp;
        final mode = (settings['mode'] as String?) ?? 'cooling';
        final fanSpeed = (settings['fanSpeed'] as String?) ?? 'auto';

        // Helper to update settings
        Future<void> updateDeviceSettings(Map<String, dynamic> newSettings,
            {bool? isActive}) async {
          try {
            final updatedDevice = device.copyWith(
              isActive: isActive ?? device.isActive,
              settings: {...settings, ...newSettings},
            );
            await firestoreService.updateDevice(userId, updatedDevice);
          } catch (e) {
            debugPrint('Error updating AC: $e');
          }
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(device.name),
            actions: [
              Switch(
                value: isOn,
                onChanged: (val) => updateDeviceSettings({}, isActive: val),
                activeThumbColor: Colors.white,
                activeTrackColor: Colors.greenAccent,
              ),
              const SizedBox(width: 16),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                // Temperature Circle
                Center(
                  child: Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _getModeColor(mode, isOn).withValues(alpha: 0.2),
                        width: 20,
                      ),
                      color: _getModeColor(mode, isOn).withValues(alpha: 0.05),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${currentTemp.toStringAsFixed(1)}°C',
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: _getModeColor(mode, isOn),
                          ),
                        ),
                        Text(
                          'Target: ${targetTemp.toStringAsFixed(1)}°C',
                          style: const TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isOn ? mode.toUpperCase() : 'OFF',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 48),

                // Temperature Slider
                if (isOn) ...[
                  const Text('Target Temperature'),
                  Slider(
                    value: targetTemp.clamp(16.0, 30.0),
                    min: 16.0,
                    max: 30.0,
                    divisions: 28,
                    activeColor: _getModeColor(mode, isOn),
                    onChanged: (val) {
                      // Interactive feedback could go here if we had local state
                    },
                    onChangeEnd: (val) =>
                        updateDeviceSettings({'targetTemp': val}),
                  ),
                ],

                const SizedBox(height: 32),

                // Mode Selection
                if (isOn) ...[
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Mode',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildModeBtn('cooling', Icons.ac_unit, Colors.blue,
                            mode, (m) => updateDeviceSettings({'mode': m})),
                        const SizedBox(width: 12),
                        _buildModeBtn(
                            'heating',
                            Icons.local_fire_department,
                            Colors.orange,
                            mode,
                            (m) => updateDeviceSettings({'mode': m})),
                        const SizedBox(width: 12),
                        _buildModeBtn(
                            'auto', Icons.hdr_auto, Colors.purple, mode,
                            (m) async {
                          // First update mode
                          await updateDeviceSettings({'mode': m});
                          // Then try to fetch weather
                          if (context.mounted)
                            _handleAutoMode(context, updateDeviceSettings);
                        }),
                        const SizedBox(width: 12),
                        _buildModeBtn('fan', Icons.air, Colors.green, mode,
                            (m) => updateDeviceSettings({'mode': m})),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Fan Speed
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Fan Speed',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: ['low', 'medium', 'high', 'auto'].map((speed) {
                      final isSelected = fanSpeed == speed;
                      return ChoiceChip(
                        label: Text(speed[0].toUpperCase() +
                            speed.substring(1).toLowerCase()),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected)
                            updateDeviceSettings({'fanSpeed': speed});
                        },
                        selectedColor:
                            _getModeColor(mode, isOn).withValues(alpha: 0.2),
                        labelStyle: TextStyle(
                          color: isSelected
                              ? _getModeColor(mode, isOn)
                              : Colors.grey[700],
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getModeColor(String mode, bool isOn) {
    if (!isOn) return Colors.grey;
    switch (mode) {
      case 'heating':
        return Colors.orange;
      case 'fan':
        return Colors.green;
      case 'auto':
        return Colors.purple;
      case 'cooling':
      default:
        return Colors.blue;
    }
  }

  Widget _buildModeBtn(String key, IconData icon, Color color,
      String currentMode, Function(String) onTap) {
    final isSelected = currentMode == key;
    return InkWell(
      onTap: () => onTap(key),
      borderRadius: BorderRadius.circular(16),
      child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color:
                isSelected ? color.withValues(alpha: 0.1) : Colors.transparent,
            border: Border.all(
                color: isSelected ? color : Colors.grey.shade300, width: 2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? color : Colors.grey),
              const SizedBox(height: 8),
              Text(
                key[0].toUpperCase() + key.substring(1),
                style: TextStyle(
                    color: isSelected ? color : Colors.grey,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal),
              ),
            ],
          )),
    );
  }

  Future<void> _handleAutoMode(BuildContext context,
      Function(Map<String, dynamic>) updateSettings) async {
    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      // No WeatherService provider usually, just an instance.
      // But if it is provided, good. If not, instantiate.
      // Based on weather_widget.dart, it instantiates `WeatherService()` directly.
      final weatherService = WeatherService();

      final currentUser = userProvider.currentUser;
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

      if (city == null || city == 'Unknown' || city.isEmpty) {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No city found for weather.')));
        return;
      }

      final data =
          await weatherService.getWeather(city, true); // true for Celsius
      if (data.containsKey('main') && data['main'].containsKey('temp')) {
        final double outsideTemp = (data['main']['temp'] as num).toDouble();
        await updateSettings({'mode': 'auto', 'outsideTemp': outsideTemp});

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Auto: Outside is $outsideTemp°C')),
          );
        }
      }
    } catch (e) {
      debugPrint('Auto mode setup error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Weather error: $e')),
        );
      }
    }
  }
}
