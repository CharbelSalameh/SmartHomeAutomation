// screens/home/add_device_page.dart (enhanced)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/user_provider.dart';
import '../../providers/theme_notifier.dart';
import '../../services/firestore_service.dart';
import '../../models/device_model.dart';
import '../../utils/helpers.dart';

/// A form page for adding new devices to the smart home.
///
/// Supports predefined and custom room/device types.
/// Validates input IP and MAC addresses.
/// Initializes devices with default settings (e.g., HVAC defaults for ACs).
class AddDevicePage extends StatefulWidget {
  const AddDevicePage({super.key});

  @override
  State<AddDevicePage> createState() => _AddDevicePageState();
}

class _AddDevicePageState extends State<AddDevicePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _customRoomController = TextEditingController();
  final TextEditingController _customDeviceTypeController =
      TextEditingController();
  final TextEditingController _ipAddressController = TextEditingController();
  final TextEditingController _macAddressController = TextEditingController();
  final TextEditingController _powerConsumptionController =
      TextEditingController();

  bool _isLoading = false;
  String _selectedRoom = RoomType.predefinedRooms.first;
  String _selectedDeviceType = DeviceType.predefinedTypes.first;
  bool _showCustomRoomInput = false;
  bool _showCustomDeviceTypeInput = false;
  bool _isActive = true;
  String? _selectedAddressId;

  @override
  void initState() {
    super.initState();
    _checkForCustomInputs();

    // Initialize selected address if available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user =
          Provider.of<UserProvider>(context, listen: false).currentUser;
      if (user != null && user.addresses.isNotEmpty) {
        setState(() {
          _selectedAddressId = user.addresses.first.id;
        });
      }
    });
  }

  /// Toggles the visibility of custom input fields based on dropdown selection.
  void _checkForCustomInputs() {
    setState(() {
      _showCustomRoomInput = _selectedRoom == 'Other';
      _showCustomDeviceTypeInput = _selectedDeviceType == 'Other';
    });
  }

  /// Validates form and saves the new device to Firestore.
  ///
  /// 1. Validates inputs (name, room, type, IP/MAC).
  /// 2. Initializes default settings based on device type.
  /// 3. Calls `FirestoreService.addDevice`.
  Future<void> _addDevice() async {
    if (!_formKey.currentState!.validate()) return;

    if (_showCustomRoomInput && _customRoomController.text.isEmpty) {
      Helpers.showSnackBar(context, 'Please enter room name', isError: true);
      return;
    }

    if (_showCustomDeviceTypeInput &&
        _customDeviceTypeController.text.isEmpty) {
      Helpers.showSnackBar(context, 'Please enter device type', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final currentUser = userProvider.currentUser;

      if (currentUser == null) {
        throw Exception('No user logged in');
      }

      final deviceType = _showCustomDeviceTypeInput
          ? _customDeviceTypeController.text.trim()
          : _selectedDeviceType;

      final Map<String, dynamic> settings = {
        'notificationsEnabled': true,
        'autoOff': false,
        'schedule': null,
      };

      // Initialize AC specific settings
      if (deviceType == 'Air Conditioner') {
        settings.addAll({
          'targetTemp': 24.0,
          'currentTemp': 22.0, // Default room temperature
          'mode': 'cooling',
          'fanSpeed': 'auto',
          'targetReached': false,
          'outsideTemp': 25.0, // Default outside temp until synced
        });
      }

      final device = Device(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        room: _showCustomRoomInput
            ? _customRoomController.text.trim()
            : _selectedRoom,
        deviceType: deviceType,
        userId: currentUser.id,
        addressId: _selectedAddressId,
        isActive: _isActive,
        ipAddress: _ipAddressController.text.trim().isEmpty
            ? null
            : _ipAddressController.text.trim(),
        macAddress: _macAddressController.text.trim().isEmpty
            ? null
            : _macAddressController.text.trim(),
        powerConsumption: _powerConsumptionController.text.trim().isEmpty
            ? null
            : double.tryParse(_powerConsumptionController.text.trim()),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isCustomRoom: _showCustomRoomInput,
        isCustomDeviceType: _showCustomDeviceTypeInput,
        settings: settings,
      );

      final firestoreService =
          Provider.of<FirestoreService>(context, listen: false);
      await firestoreService.addDevice(currentUser.id, device);

      if (!mounted) return;

      Helpers.showSnackBar(context, 'Device added successfully!');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      Helpers.showSnackBar(context, 'Error adding device: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String? _requiredValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter $fieldName';
    }
    return null;
  }

  String? _validateIPAddress(String? value) {
    if (value == null || value.isEmpty) return null;

    final ipRegex = RegExp(
        r'^((25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$');
    if (!ipRegex.hasMatch(value)) {
      return 'Please enter a valid IP address';
    }
    return null;
  }

  String? _validateMACAddress(String? value) {
    if (value == null || value.isEmpty) return null;

    final macRegex = RegExp(r'^([0-9A-Fa-f]{2}[:-]){5}([0-9A-Fa-f]{2})$');
    if (!macRegex.hasMatch(value)) {
      return 'Please enter a valid MAC address';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Device'),
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: () => Provider.of<ThemeNotifier>(context, listen: false)
                .toggleTheme(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              Text(
                'Add New Device',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              // Device Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Device Name *',
                  prefixIcon: Icon(Icons.devices),
                  hintText: 'e.g., Living Room Light',
                ),
                validator: (value) => _requiredValidator(value, 'device name'),
              ),
              const SizedBox(height: 20),

              // Active Status
              SwitchListTile(
                title: const Text('Device Active'),
                subtitle: const Text('Turn this device on/off'),
                value: _isActive,
                onChanged: (value) => setState(() => _isActive = value),
              ),
              const SizedBox(height: 20),

              // Address Selection
              if (Provider.of<UserProvider>(context)
                      .currentUser
                      ?.addresses
                      .isNotEmpty ??
                  false) ...[
                Text(
                  'Address Location *',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _selectedAddressId,
                  items: Provider.of<UserProvider>(context)
                      .currentUser!
                      .addresses
                      .map((address) {
                    return DropdownMenuItem(
                      value: address.id,
                      child: Text(address.nickname),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedAddressId = value;
                    });
                  },
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.location_on),
                  ),
                  validator: (value) =>
                      value == null ? 'Please select an address' : null,
                ),
                const SizedBox(height: 20),
              ],

              // Room Selection
              Text(
                'Room Location *',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedRoom,
                items: RoomType.predefinedRooms.map((room) {
                  return DropdownMenuItem(
                    value: room,
                    child: Row(
                      children: [
                        Text(RoomType.roomIcons[room] ?? '🏠'),
                        const SizedBox(width: 8),
                        Text(room),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedRoom = value!;
                    _checkForCustomInputs();
                  });
                },
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // Custom Room Input
              if (_showCustomRoomInput) ...[
                TextFormField(
                  controller: _customRoomController,
                  decoration: const InputDecoration(
                    labelText: 'Custom Room Name *',
                    prefixIcon: Icon(Icons.room),
                    hintText: 'e.g., Basement, Balcony, etc.',
                  ),
                  validator: (value) => _showCustomRoomInput
                      ? _requiredValidator(value, 'room name')
                      : null,
                ),
                const SizedBox(height: 16),
              ],

              // Device Type Selection
              Text(
                'Device Type *',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedDeviceType,
                items: DeviceType.predefinedTypes.map((type) {
                  final iconData = DeviceType.deviceIcons[type];
                  return DropdownMenuItem(
                    value: type,
                    child: Row(
                      children: [
                        Text(iconData?['icon'] ?? '⚙️'),
                        const SizedBox(width: 8),
                        Text(type),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedDeviceType = value!;
                    _checkForCustomInputs();
                  });
                },
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // Custom Device Type Input
              if (_showCustomDeviceTypeInput) ...[
                TextFormField(
                  controller: _customDeviceTypeController,
                  decoration: const InputDecoration(
                    labelText: 'Custom Device Type *',
                    prefixIcon: Icon(Icons.category),
                    hintText: 'e.g., Smart Blinds, Air Purifier, etc.',
                  ),
                  validator: (value) => _showCustomDeviceTypeInput
                      ? _requiredValidator(value, 'device type')
                      : null,
                ),
                const SizedBox(height: 16),
              ],

              // Advanced Settings
              const SizedBox(height: 24),
              Text(
                'Advanced Settings (Optional)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 16),

              // IP Address
              TextFormField(
                controller: _ipAddressController,
                decoration: const InputDecoration(
                  labelText: 'IP Address',
                  prefixIcon: Icon(Icons.computer),
                  hintText: '192.168.1.100',
                ),
                validator: _validateIPAddress,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),

              // MAC Address
              TextFormField(
                controller: _macAddressController,
                decoration: const InputDecoration(
                  labelText: 'MAC Address',
                  prefixIcon: Icon(Icons.network_check),
                  hintText: 'AA:BB:CC:DD:EE:FF',
                ),
                validator: _validateMACAddress,
              ),
              const SizedBox(height: 16),

              // Power Consumption
              TextFormField(
                controller: _powerConsumptionController,
                decoration: const InputDecoration(
                  labelText: 'Power Consumption (Watts)',
                  prefixIcon: Icon(Icons.bolt),
                  hintText: 'e.g., 60',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 32),

              // Submit Button
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _addDevice,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Add Device',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _customRoomController.dispose();
    _customDeviceTypeController.dispose();
    _ipAddressController.dispose();
    _macAddressController.dispose();
    _powerConsumptionController.dispose();
    super.dispose();
  }
}
