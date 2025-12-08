// screens/home/devices_page.dart (enhanced)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smarthomeautomation/screens/home/add_device_page.dart';

import '../../providers/auth_provider.dart';
import '../../providers/theme_notifier.dart';
import '../devices/ac_control_page.dart';
import '../../services/firestore_service.dart';
import '../../models/device_model.dart';
import '../../utils/helpers.dart';

class DevicesPage extends StatefulWidget {
  const DevicesPage({super.key});

  @override
  State<DevicesPage> createState() => _DevicesPageState();
}

class _DevicesPageState extends State<DevicesPage> {
  String _filterRoom = 'All Rooms';
  String _searchQuery = '';
  List<String> _availableRoomsList = ['All Rooms']; // Initialize with default

  List<String> _getAvailableRooms(List<Device> devices) {
    final rooms = devices.map((d) => d.room).toSet().toList();
    rooms.insert(0, 'All Rooms');
    return rooms;
  }

  List<Device> _filterDevices(List<Device> devices) {
    var filtered = devices;

    // Filter by room
    if (_filterRoom != 'All Rooms') {
      filtered =
          filtered.where((device) => device.room == _filterRoom).toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((device) =>
              device.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              device.deviceType
                  .toLowerCase()
                  .contains(_searchQuery.toLowerCase()) ||
              device.room.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUser = authProvider.currentUser;

    if (currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Devices')),
        body: const Center(child: Text('Please login to view devices')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Devices'),
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_6),
            onPressed: () => Provider.of<ThemeNotifier>(context, listen: false)
                .toggleTheme(),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              authProvider.logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Device>>(
        stream: Provider.of<FirestoreService>(context)
            .getUserDevicesStream(currentUser.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final devices = snapshot.data ?? [];
          final filteredDevices = _filterDevices(devices);

          // Update available rooms when devices change
          if (devices.isNotEmpty) {
            final newRooms = _getAvailableRooms(devices);
            if (newRooms.length != _availableRoomsList.length) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                setState(() {
                  _availableRoomsList = newRooms;
                });
              });
            }
          }

          return Column(
            children: [
              // Search and Filter Bar
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Search Bar
                    TextField(
                      decoration: InputDecoration(
                        hintText: 'Search devices...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (value) =>
                          setState(() => _searchQuery = value),
                    ),
                    const SizedBox(height: 12),
                    // Room Filter
                    DropdownButtonFormField<String>(
                      initialValue: _filterRoom,
                      items: _availableRoomsList.map((room) {
                        return DropdownMenuItem<String>(
                          value: room,
                          child: Text(room),
                        );
                      }).toList(),
                      onChanged: (value) =>
                          setState(() => _filterRoom = value!),
                      decoration: InputDecoration(
                        labelText: 'Filter by Room',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Devices Count
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${filteredDevices.length} device${filteredDevices.length != 1 ? 's' : ''}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (_filterRoom != 'All Rooms' || _searchQuery.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _filterRoom = 'All Rooms';
                            _searchQuery = '';
                          });
                        },
                        child: const Text('Clear Filters'),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Devices List
              if (filteredDevices.isEmpty)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.devices_other,
                        size: 64,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        devices.isEmpty
                            ? 'No devices yet'
                            : 'No devices match your filters',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        devices.isEmpty
                            ? 'Add your first device to get started'
                            : 'Try changing your search or filters',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.6),
                            ),
                      ),
                    ],
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredDevices.length,
                    itemBuilder: (context, index) {
                      final device = filteredDevices[index];
                      return _DeviceCard(device: device);
                    },
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddDevicePage()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  final Device device;

  const _DeviceCard({required this.device});

  Future<void> _toggleDeviceStatus(BuildContext context) async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentUser = authProvider.currentUser;
      final firestoreService =
          Provider.of<FirestoreService>(context, listen: false);

      if (currentUser == null) return;

      final updatedDevice = device.copyWith(isActive: !device.isActive);
      await firestoreService.updateDevice(currentUser.id, updatedDevice);

      if (!context.mounted) return;

      Helpers.showSnackBar(context,
          'Device ${updatedDevice.isActive ? 'activated' : 'deactivated'}');
    } catch (e) {
      Helpers.showSnackBar(context, 'Error updating device: $e', isError: true);
    }
  }

  Future<void> _deleteDevice(BuildContext context) async {
    final confirmed = await Helpers.showConfirmationDialog(
      context,
      title: 'Delete Device',
      content:
          'Are you sure you want to delete "${device.name}"? This action cannot be undone.',
    );

    if (confirmed) {
      try {
        if (!context.mounted) return;

        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final currentUser = authProvider.currentUser;
        final firestoreService =
            Provider.of<FirestoreService>(context, listen: false);

        if (currentUser == null) return;

        await firestoreService.deleteDevice(currentUser.id, device.id);
        if (!context.mounted) return;
        Helpers.showSnackBar(context, 'Device deleted successfully');
      } catch (e) {
        if (!context.mounted) return;
        Helpers.showSnackBar(context, 'Error deleting device: $e',
            isError: true);
      }
    }
  }

  void _showDeviceDetails(BuildContext context) {
    if (device.deviceType == 'Air Conditioner') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ACControlPage(device: device),
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _DeviceDetailsSheet(device: device),
    );
  }

  @override
  Widget build(BuildContext context) {
    final deviceIcon = DeviceType.deviceIcons[device.deviceType];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: (deviceIcon?['color'] as Color?)?.withValues(alpha: 0.1) ??
                Colors.grey.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Text(
            deviceIcon?['icon'] ?? '⚙️',
            style: const TextStyle(fontSize: 20),
          ),
        ),
        title: Text(device.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${device.deviceType} • ${device.room}'),
            if (device.powerConsumption != null)
              Text('${device.powerConsumption}W'),
            if (device.isCustomRoom || device.isCustomDeviceType)
              Text(
                'Custom ${device.isCustomRoom ? 'Room' : ''}'
                '${device.isCustomRoom && device.isCustomDeviceType ? ' & ' : ''}'
                '${device.isCustomDeviceType ? 'Type' : ''}',
                style: const TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Status Indicator
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: device.isActive ? Colors.green : Colors.grey,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            // Toggle Switch
            Switch(
              value: device.isActive,
              onChanged: (value) => _toggleDeviceStatus(context),
            ),
            // Delete Button
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.grey),
              onPressed: () => _deleteDevice(context),
              tooltip: 'Delete Device',
            ),
          ],
        ),
        onTap: () => _showDeviceDetails(context),
        onLongPress: () => _deleteDevice(context),
      ),
    );
  }
}

class _DeviceDetailsSheet extends StatelessWidget {
  final Device device;

  const _DeviceDetailsSheet({required this.device});

  @override
  Widget build(BuildContext context) {
    final deviceIcon = DeviceType.deviceIcons[device.deviceType];

    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 60,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: (deviceIcon?['color'] as Color?)
                          ?.withValues(alpha: 0.1) ??
                      Colors.grey.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  deviceIcon?['icon'] ?? '⚙️',
                  style: const TextStyle(fontSize: 24),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      device.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      '${device.deviceType} • ${device.room}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Device Details
          _DetailItem(
            icon: Icons.power,
            title: 'Status',
            value: device.isActive ? 'Active' : 'Inactive',
            valueColor: device.isActive ? Colors.green : Colors.grey,
          ),
          if (device.ipAddress != null)
            _DetailItem(
              icon: Icons.computer,
              title: 'IP Address',
              value: device.ipAddress!,
            ),
          if (device.macAddress != null)
            _DetailItem(
              icon: Icons.network_check,
              title: 'MAC Address',
              value: device.macAddress!,
            ),
          if (device.powerConsumption != null)
            _DetailItem(
              icon: Icons.bolt,
              title: 'Power Consumption',
              value: '${device.powerConsumption}W',
            ),
          _DetailItem(
            icon: Icons.calendar_today,
            title: 'Added',
            value: Helpers.formatDate(device.createdAt, format: 'MMM dd, yyyy'),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color? valueColor;

  const _DetailItem({
    required this.icon,
    required this.title,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: valueColor,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}
