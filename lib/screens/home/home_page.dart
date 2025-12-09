import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/device_model.dart';
import '../../services/firestore_service.dart';
import '../../widgets/weather_widget.dart';
import '../profile/add_address_page.dart';
import '../profile/edit_address_page.dart';
import '../devices/ac_control_page.dart';
import '../../models/notification_model.dart';

/// The main dashboard of the application.
///
/// Displays a bottom navigation bar to switch between:
/// 1. Home Dashboard (Devices list, Weather, Address selector)
/// 2. Notification Center
/// 3. Menu (Profile, Settings, Security, Support, Logout)
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  List<Device> devices = [];

  @override
  void initState() {
    super.initState();
    _loadDevices();
  }

  /// Fetches the current user's devices from Firestore.
  Future<void> _loadDevices() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final firestoreService =
        Provider.of<FirestoreService>(context, listen: false);
    final userId = authProvider.currentUser?.id;

    if (userId != null) {
      try {
        final loadedDevices = await firestoreService.getUserDevices(userId);
        if (!mounted) return;
        setState(() {
          devices = loadedDevices;
        });
      } catch (e) {
        // Handle error
        debugPrint('Error loading devices: $e');
      }
    }
  }

  /// Opens the "Add Device" page and reloads the list upon return.
  Future<void> _addDeviceDialog() async {
    // Navigate to the full-featured AddDevicePage
    await Navigator.pushNamed(context, '/add-device');
    if (!mounted) return;
    // Reload devices after returning from add device page
    _loadDevices();
  }

  /// Toggles the active status of a device (on/off).
  ///
  /// Offers an optimistic UI update, reverting if the API call fails.
  Future<void> _toggleDevice(Device device) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final firestoreService =
        Provider.of<FirestoreService>(context, listen: false);
    final userId = userProvider.currentUser?.id;

    if (userId == null) return;

    final index = devices.indexWhere((d) => d.id == device.id);
    if (index == -1) return;

    final newState = !device.isActive;

    setState(() {
      devices[index] = device.copyWith(isActive: newState);
    });

    try {
      await firestoreService.toggleDeviceStatus(userId, device.id, newState);
    } catch (e) {
      if (!mounted) return;
      // Revert on error
      setState(() {
        devices[index] = device.copyWith(isActive: !newState);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update device: $e')),
      );
    }
  }

  /// Deletes a device after user confirmation.
  Future<void> _deleteDevice(Device device) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final firestoreService =
        Provider.of<FirestoreService>(context, listen: false);
    final userId = userProvider.currentUser?.id;

    if (userId == null) return;

    final index = devices.indexWhere((d) => d.id == device.id);
    if (index == -1) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Device'),
        content: Text(
            'Are you sure you want to delete "${device.name}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      devices.removeAt(index);
    });

    try {
      await firestoreService.deleteDevice(userId, device.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${device.name} removed'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } catch (e) {
      // Revert (reload devices)
      _loadDevices();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete device: $e')),
      );
    }
  }

  /// Launches the default email client to contact support.
  Future<void> _sendSupportEmail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'csalameh131@gmail.com',
      queryParameters: {'subject': 'Support Request'},
    );

    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch email app')),
        );
      }
    }
  }

  Widget _buildHeader() {
    final authProvider = Provider.of<AuthProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    final currentUser = userProvider.currentUser ?? authProvider.currentUser;
    final l10n = AppLocalizations.of(context)!;

    // Debug: Print the profile picture URL
    debugPrint(
        'HomePage: Profile Picture URL: ${currentUser?.profilePictureUrl}');

    // Get current address based on currentAddressId
    String address = l10n.address;
    if (currentUser?.addresses.isNotEmpty ?? false) {
      final currentAddress = currentUser!.addresses.firstWhere(
        (a) =>
            a.id ==
            (currentUser.currentAddressId ?? currentUser.addresses.first.id),
        orElse: () => currentUser.addresses.first,
      );
      address = currentAddress.nickname;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.deepPurple.shade400, Colors.purple.shade600],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.welcomeBack(
                      currentUser != null && currentUser.firstname.isNotEmpty
                          ? currentUser.firstname
                          : (currentUser != null && currentUser.email.isNotEmpty
                              ? currentUser.email.split('@').first
                              : 'User'),
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  const WeatherWidget(),
                  const SizedBox(width: 12),
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    child: currentUser?.profilePictureUrl != null &&
                            currentUser!.profilePictureUrl!.isNotEmpty
                        ? ClipOval(
                            child: InkWell(
                              onTap: () => setState(() => _selectedIndex = 2),
                              child: Image.network(
                                currentUser.profilePictureUrl!,
                                width: 40,
                                height: 40,
                                fit: BoxFit.cover,
                                loadingBuilder:
                                    (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return const Center(
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          Colors.white,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                errorBuilder: (context, error, stackTrace) {
                                  return IconButton(
                                    icon: const Icon(Icons.person,
                                        color: Colors.white),
                                    onPressed: () =>
                                        setState(() => _selectedIndex = 2),
                                  );
                                },
                              ),
                            ),
                          )
                        : IconButton(
                            icon: const Icon(Icons.person, color: Colors.white),
                            onPressed: () => setState(() => _selectedIndex = 2),
                          ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    address,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                // Edit Button
                if (currentUser?.addresses.isNotEmpty ?? false)
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.white, size: 20),
                    tooltip: 'Edit Address',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      final currentAddress = currentUser!.addresses.firstWhere(
                        (a) =>
                            a.id ==
                            (currentUser.currentAddressId ??
                                currentUser.addresses.first.id),
                        orElse: () => currentUser.addresses.first,
                      );
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              EditAddressPage(address: currentAddress),
                        ),
                      );
                    },
                  ),
                const SizedBox(width: 12),
                // Add Button
                IconButton(
                  icon: const Icon(Icons.add_circle,
                      color: Colors.white, size: 20),
                  tooltip: 'Add Address',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddAddressPage(),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
                // Dropdown
                if (currentUser?.addresses.isNotEmpty ?? false)
                  PopupMenuButton<String>(
                    icon:
                        const Icon(Icons.arrow_drop_down, color: Colors.white),
                    tooltip: 'Select Address',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onSelected: (String addressId) async {
                      try {
                        await userProvider.setCurrentAddress(addressId);
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error setting address: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
                    itemBuilder: (BuildContext context) {
                      return currentUser!.addresses.map((addr) {
                        final isCurrent = addr.id ==
                            (currentUser.currentAddressId ??
                                currentUser.addresses.first.id);
                        return PopupMenuItem<String>(
                          value: addr.id,
                          child: Row(
                            children: [
                              if (isCurrent)
                                const Icon(Icons.check,
                                    color: Colors.deepPurple, size: 16),
                              if (isCurrent) const SizedBox(width: 8),
                              Text(
                                addr.nickname,
                                style: TextStyle(
                                  fontWeight: isCurrent
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isCurrent ? Colors.deepPurple : null,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList();
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceCard(Device device, int index) {
    final deviceTypeInfo = DeviceType.deviceIcons[device.deviceType] ??
        DeviceType.deviceIcons['Other']!;
    final icon = deviceTypeInfo['icon'] as String;
    final color = deviceTypeInfo['color'] as Color;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: 0.1),
              color.withValues(alpha: 0.05),
            ],
          ),
        ),
        child: ListTile(
          onTap: () {
            if (device.deviceType == 'Air Conditioner') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ACControlPage(device: device),
                ),
              );
            }
          },
          contentPadding: const EdgeInsets.all(16),
          leading: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Text(icon, style: const TextStyle(fontSize: 20)),
          ),
          title: Text(
            device.name,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          subtitle: Text(
            '${device.deviceType} • ${device.room}',
            style: TextStyle(
              color: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.color
                  ?.withValues(alpha: 0.8),
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.grey),
                onPressed: () => _deleteDevice(device),
                tooltip: 'Delete Device',
              ),
              Switch(
                value: device.isActive,
                onChanged: (_) => _toggleDevice(device),
                activeThumbColor: color,
              ),
            ],
          ),
          onLongPress: () => _deleteDevice(device),
        ),
      ),
    );
  }

  Widget _buildHomeContent() {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Expanded(
                  child: _getFilteredDevices().isEmpty
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.devices_other,
                              size: 80,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              l10n.noDevices,
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.addFirstDevice,
                              style: TextStyle(color: Colors.grey.shade500),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        )
                      : ListView.separated(
                          itemCount: _getFilteredDevices().length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) => _buildDeviceCard(
                              _getFilteredDevices()[index], index),
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Device> _getFilteredDevices() {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final currentUser = userProvider.currentUser;

    // Filter by current address if one is set
    if (currentUser?.currentAddressId != null) {
      return devices
          .where((d) => d.addressId == currentUser!.currentAddressId)
          .toList();
    }

    // Otherwise show all devices
    return devices;
  }

  Widget _buildNotifications() {
    final userProvider = Provider.of<UserProvider>(context);
    final firestoreService =
        Provider.of<FirestoreService>(context, listen: false);
    final userId = userProvider.currentUser?.id;

    if (userId == null) return _buildHeader();

    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: StreamBuilder<List<AppNotification>>(
            stream: firestoreService.getUserNotificationsStream(userId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.notifications_none,
                        size: 80,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No notifications',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'You\'re all caught up!',
                        style: TextStyle(color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                );
              }

              final notifications = snapshot.data!;
              return ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notification = notifications[index];
                  return Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    elevation: notification.isRead ? 0 : 2,
                    color: notification.isRead
                        ? Theme.of(context).colorScheme.surfaceContainerHighest
                        : Theme.of(context).colorScheme.surface,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: notification.isRead
                            ? Colors.grey
                            : Colors.deepPurple,
                        child: const Icon(Icons.notifications,
                            color: Colors.white, size: 20),
                      ),
                      title: Text(
                        notification.title,
                        style: TextStyle(
                          fontWeight: notification.isRead
                              ? FontWeight.normal
                              : FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            notification.message,
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatTimestamp(notification.timestamp),
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant
                                  .withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                      onTap: () async {
                        if (!notification.isRead) {
                          await firestoreService.markNotificationAsRead(
                              userId, notification.id);
                        }
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  Widget _buildMenu() {
    final userProvider = Provider.of<UserProvider>(context);
    final currentUser = userProvider.currentUser;
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildMenuCard(
                icon: Icons.person,
                title: l10n.profile,
                subtitle: currentUser != null &&
                        (currentUser.firstname.isNotEmpty ||
                            currentUser.lastname.isNotEmpty)
                    ? '${currentUser.firstname} ${currentUser.lastname}'.trim()
                    : (currentUser?.email ?? 'User'),
                onTap: () => Navigator.pushNamed(context, '/profile'),
              ),
              _buildMenuCard(
                icon: Icons.settings,
                title: l10n.settings,
                subtitle: 'App preferences and configuration',
                onTap: () => Navigator.pushNamed(context, '/settings'),
              ),
              _buildMenuCard(
                icon: Icons.security,
                title: l10n.security,
                subtitle: 'Privacy and security settings',
                onTap: () => Navigator.pushNamed(context, '/security'),
              ),
              _buildMenuCard(
                icon: Icons.help,
                title: l10n.helpSupport,
                subtitle: 'Get help and contact support',
                onTap: _sendSupportEmail,
              ),
              const SizedBox(height: 20),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.logout, color: Colors.red.shade600),
                  ),
                  title: Text(
                    l10n.logout,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade600,
                    ),
                  ),
                  subtitle: Text(
                    'Sign out of your account',
                    style: TextStyle(color: Colors.red.shade400),
                  ),
                  onTap: () {
                    Provider.of<AuthProvider>(context, listen: false).logout();
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                  trailing: Icon(
                    Icons.chevron_right,
                    color: Colors.red.shade400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.deepPurple.shade100,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.deepPurple.shade600),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(subtitle, style: TextStyle(color: Colors.grey.shade600)),
        onTap: onTap,
        trailing: Icon(Icons.chevron_right, color: Colors.grey.shade400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    switch (_selectedIndex) {
      case 0:
        body = _buildHomeContent();
        break;
      case 1:
        body = _buildNotifications();
        break;
      default:
        body = _buildMenu();
    }

    return Scaffold(
      // Removed fixed backgroundColor to allow theme to take effect
      body: body,
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              onPressed: _addDeviceDialog,
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.add, size: 28),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
                blurRadius: 20, color: Colors.black.withValues(alpha: 0.1)),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          child: Builder(
            builder: (builderContext) {
              final userProvider = Provider.of<UserProvider>(builderContext);
              final firestoreService =
                  Provider.of<FirestoreService>(builderContext, listen: false);

              return StreamBuilder<List<AppNotification>>(
                stream: userProvider.currentUser?.id != null
                    ? firestoreService.getUserNotificationsStream(
                        userProvider.currentUser!.id)
                    : null,
                builder: (context, snapshot) {
                  // Count unread notifications
                  int unreadCount = 0;
                  if (snapshot.hasData) {
                    unreadCount = snapshot.data!.where((n) => !n.isRead).length;
                  }

                  return BottomNavigationBar(
                    currentIndex: _selectedIndex,
                    onTap: (index) => setState(() => _selectedIndex = index),
                    backgroundColor: Theme.of(context)
                            .bottomNavigationBarTheme
                            .backgroundColor ??
                        Colors.white,
                    selectedItemColor: Colors.deepPurple,
                    unselectedItemColor: Colors.grey.shade600,
                    selectedLabelStyle:
                        const TextStyle(fontWeight: FontWeight.w500),
                    type: BottomNavigationBarType.fixed,
                    elevation: 0,
                    items: [
                      const BottomNavigationBarItem(
                        icon: Icon(Icons.home_rounded),
                        activeIcon: Icon(Icons.home_filled),
                        label: 'Home',
                      ),
                      BottomNavigationBarItem(
                        icon: unreadCount > 0
                            ? Badge(
                                label: Text(
                                  unreadCount.toString(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                backgroundColor: Colors.deepPurple,
                                child: const Icon(Icons.notifications_outlined),
                              )
                            : const Icon(Icons.notifications_outlined),
                        activeIcon: unreadCount > 0
                            ? Badge(
                                label: Text(
                                  unreadCount.toString(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                backgroundColor: Colors.deepPurple,
                                child: const Icon(Icons.notifications),
                              )
                            : const Icon(Icons.notifications),
                        label: 'Alerts',
                      ),
                      const BottomNavigationBarItem(
                        icon: Icon(Icons.menu_rounded),
                        activeIcon: Icon(Icons.menu),
                        label: 'Menu',
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
