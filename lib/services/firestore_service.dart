// services/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';

import '../models/user_model.dart';
import '../models/device_model.dart';
import '../models/app_settings.dart';
import '../models/notification_model.dart';

/// Service responsible for all interactions with Cloud Firestore.
///
/// Handles CRUD operations for Users, Devices, Notifications, and Settings.
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collections
  CollectionReference get usersCollection => _firestore.collection('users');
  CollectionReference get settingsCollection =>
      _firestore.collection('user_settings');

  // Subcollections
  CollectionReference getUserDevicesCollection(String userId) =>
      usersCollection.doc(userId).collection('devices');

  // Password hashing
  static String hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // ========== USER METHODS ==========

  /// Creates a new user in Firestore.
  ///
  /// [user]: The [AppUser] object to create.
  /// Throws an exception if the email already exists or if the operation fails.
  Future<void> createUser(AppUser user) async {
    try {
      // Check if email already exists
      final existingEmail = await getUserByEmail(user.email);
      if (existingEmail != null) {
        throw Exception('Email already exists');
      }

      // Use email as document ID (normalized to lowercase)
      await usersCollection.doc(user.email.toLowerCase()).set(user.toMap());
    } catch (e) {
      throw Exception('Failed to create user: $e');
    }
  }

// Add these methods to your existing FirestoreService class

  /// Retrieves user settings from Firestore.
  ///
  /// [userId]: The user's ID.
  /// Returns [AppSettings] if found, otherwise `null`.
  Future<AppSettings?> getSettings(String userId) async {
    try {
      final doc =
          await _firestore.collection('user_settings').doc(userId).get();
      if (doc.exists) {
        return AppSettings.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting settings: $e');
      return null;
    }
  }

  /// Saves user settings to Firestore.
  ///
  /// [settings]: The [AppSettings] object to save.
  Future<void> saveSettings(AppSettings settings) async {
    try {
      await _firestore
          .collection('user_settings')
          .doc(settings.userId)
          .set(settings.toMap());
    } catch (e) {
      debugPrint('Error saving settings: $e');
      rethrow;
    }
  }

  /// Fetches a user by their ID.
  ///
  /// [userId]: The ID of the user to fetch.
  /// Returns [AppUser] if found, otherwise `null`.
  Future<AppUser?> getUserById(String userId) async {
    try {
      final doc = await usersCollection.doc(userId).get();
      if (doc.exists) {
        return AppUser.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  /// Fetches a user by their email address.
  ///
  /// [email]: The email address to search for.
  /// Returns [AppUser] if found, otherwise `null`.
  Future<AppUser?> getUserByEmail(String email) async {
    try {
      // Since email is now the document ID, fetch directly
      final doc = await usersCollection.doc(email.toLowerCase()).get();

      if (doc.exists) {
        return AppUser.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user by email: $e');
    }
  }

  /// Fetches a user by their username.
  ///
  /// [username]: The username to search for.
  /// Returns [AppUser] if found, otherwise `null`.
  Future<AppUser?> getUserByUsername(String username) async {
    try {
      final query = await usersCollection
          .where('username', isEqualTo: username.toLowerCase())
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        return AppUser.fromMap(query.docs.first.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user by username: $e');
    }
  }

  /// Updates an existing user's profile.
  ///
  /// [user]: The [AppUser] object with updated fields.
  Future<void> updateUser(AppUser user) async {
    try {
      await usersCollection.doc(user.email.toLowerCase()).update(user.toMap());
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

  /// Deletes a user account and all associated data permanently.
  ///
  /// This includes the user document, devices, notifications, and settings.
  /// [userEmail]: The email of the user to delete.
  Future<void> deleteUser(String userEmail) async {
    try {
      final normalizedEmail = userEmail.toLowerCase();

      // Delete user's devices first
      final devices = await getUserDevices(normalizedEmail);
      for (final device in devices) {
        await deleteDevice(normalizedEmail, device.id);
      }

      // Delete user's notifications
      final notificationsSnapshot = await usersCollection
          .doc(normalizedEmail)
          .collection('notifications')
          .get();

      final batch = _firestore.batch();
      for (final doc in notificationsSnapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      // Delete user's settings
      await settingsCollection.doc(normalizedEmail).delete();

      // Finally delete the user
      await usersCollection.doc(normalizedEmail).delete();
    } catch (e) {
      throw Exception('Failed to delete user: $e');
    }
  }

  /// Checks if an email address is already registered.
  ///
  /// Returns `true` if the email exists, `false` otherwise.
  Future<bool> checkEmailExists(String email) async {
    try {
      final user = await getUserByEmail(email);
      return user != null;
    } catch (e) {
      throw Exception('Failed to check email existence: $e');
    }
  }

  /// Checks if a username is already taken.
  ///
  /// Returns `true` if the username exists, `false` otherwise.
  Future<bool> checkUsernameExists(String username) async {
    try {
      final user = await getUserByUsername(username);
      return user != null;
    } catch (e) {
      throw Exception('Failed to check username existence: $e');
    }
  }

  // ========== DEVICE METHODS ==========

  /// Adds a new device for a user.
  ///
  /// [userId]: The ID of the user.
  /// [device]: The [Device] object to add.
  /// Throws an exception if a device with the same name already exists for the user.
  Future<void> addDevice(String userId, Device device) async {
    try {
      // Check if device with same name already exists for this user
      final existingDevices = await getUserDevices(userId);
      final duplicateDevice = existingDevices.firstWhere(
        (d) => d.name.toLowerCase() == device.name.toLowerCase(),
        orElse: () => Device(
          id: '',
          name: '',
          room: '',
          deviceType: '',
          userId: '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );

      if (duplicateDevice.id.isNotEmpty) {
        throw Exception('A device with this name already exists');
      }

      await getUserDevicesCollection(userId).doc(device.id).set(device.toMap());
    } catch (e) {
      throw Exception('Failed to add device: $e');
    }
  }

  /// Retrieves all devices associated with a user.
  ///
  /// [userId]: The ID of the user.
  /// Returns a list of [Device] objects.
  Future<List<Device>> getUserDevices(String userId) async {
    try {
      final querySnapshot = await getUserDevicesCollection(userId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Device.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to get user devices: $e');
    }
  }

  /// Returns a real-time stream of the user's devices.
  ///
  /// [userId]: The ID of the user.
  /// Returns a Stream emitting lists of [Device] objects.
  Stream<List<Device>> getUserDevicesStream(String userId) {
    return getUserDevicesCollection(userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Device.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }

  /// Returns a real-time stream of a single device.
  ///
  /// [userId]: The user's ID.
  /// [deviceId]: The device's ID.
  Stream<Device> getDeviceStream(String userId, String deviceId) {
    return getUserDevicesCollection(userId)
        .doc(deviceId)
        .snapshots()
        .map((doc) => Device.fromMap(doc.data() as Map<String, dynamic>));
  }

  /// Updates an existing device's information.
  ///
  /// [userId]: The user's ID.
  /// [device]: The updated [Device] object.
  Future<void> updateDevice(String userId, Device device) async {
    try {
      await getUserDevicesCollection(userId)
          .doc(device.id)
          .update(device.toMap());
    } catch (e) {
      throw Exception('Failed to update device: $e');
    }
  }

  /// Deletes a specific device.
  ///
  /// [userId]: The user's ID.
  /// [deviceId]: The ID of the device to delete.
  Future<void> deleteDevice(String userId, String deviceId) async {
    try {
      await getUserDevicesCollection(userId).doc(deviceId).delete();
    } catch (e) {
      throw Exception('Failed to delete device: $e');
    }
  }

  /// Deletes all devices associated with a specific address ID.
  ///
  /// [userId]: The user's ID.
  /// [addressId]: The ID of the address.
  Future<void> deleteDevicesByAddressId(String userId, String addressId) async {
    try {
      final querySnapshot = await getUserDevicesCollection(userId)
          .where('addressId', isEqualTo: addressId)
          .get();

      final batch = _firestore.batch();
      for (final doc in querySnapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to delete devices by address: $e');
    }
  }

  /// Fetches devices located in a specific room.
  ///
  /// [userId]: The user's ID.
  /// [room]: The room name to filter by.
  Future<List<Device>> getDevicesByRoom(String userId, String room) async {
    try {
      final querySnapshot = await getUserDevicesCollection(userId)
          .where('room', isEqualTo: room)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Device.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to get devices by room: $e');
    }
  }

  /// Fetches devices of a specific type.
  ///
  /// [userId]: The user's ID.
  /// [deviceType]: The type of device to filter by (e.g., 'AC', 'Light').
  Future<List<Device>> getDevicesByType(
      String userId, String deviceType) async {
    try {
      final querySnapshot = await getUserDevicesCollection(userId)
          .where('deviceType', isEqualTo: deviceType)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Device.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to get devices by type: $e');
    }
  }

  /// Toggles the active status of a device (On/Off).
  ///
  /// [userId]: The user's ID.
  /// [deviceId]: The device's ID.
  /// [isActive]: The new status (true for On, false for Off).
  Future<void> toggleDeviceStatus(
      String userId, String deviceId, bool isActive) async {
    try {
      await getUserDevicesCollection(userId).doc(deviceId).update({
        'isActive': isActive,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to toggle device status: $e');
    }
  }

  // ========== SETTINGS METHODS ==========

  /// Saves or updates the full settings object for a user.
  ///
  /// [settings]: The [AppSettings] to save.
  Future<void> saveUserSettings(AppSettings settings) async {
    try {
      await settingsCollection.doc(settings.userId).set(settings.toMap());
    } catch (e) {
      throw Exception('Failed to save settings: $e');
    }
  }

  /// Retrieves user settings from Firestore.
  ///
  /// [userId]: The user's ID.
  /// Returns [AppSettings] if found, otherwise `null`.
  Future<AppSettings?> getUserSettings(String userId) async {
    try {
      final doc = await settingsCollection.doc(userId).get();
      if (doc.exists) {
        return AppSettings.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user settings: $e');
    }
  }

  /// Returns a real-time stream of the user's settings.
  ///
  /// [userId]: The user's ID.
  /// Returns a Stream emitting [AppSettings]? which can be null if not set.
  Stream<AppSettings?> getUserSettingsStream(String userId) {
    return settingsCollection.doc(userId).snapshots().map((snapshot) {
      if (snapshot.exists) {
        return AppSettings.fromMap(snapshot.data() as Map<String, dynamic>);
      }
      return null;
    });
  }

  /// Updates specific fields in the user's settings document.
  ///
  /// [userId]: The user's ID.
  /// [updates]: A map of field names and values to update.
  Future<void> updateUserSettings(
      String userId, Map<String, dynamic> updates) async {
    try {
      await settingsCollection.doc(userId).update({
        ...updates,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to update settings: $e');
    }
  }

  // ========== ANALYTICS & STATS ==========

  /// Calculates statistics aggregated from the user's devices.
  ///
  /// Includes count of total devices, active devices, devices by room, etc.
  /// [userId]: The user's ID.
  /// Returns a Map containing various statistics.
  Future<Map<String, dynamic>> getUserDeviceStats(String userId) async {
    try {
      final devices = await getUserDevices(userId);

      final totalDevices = devices.length;
      final activeDevices = devices.where((d) => d.isActive).length;
      final rooms = devices.map((d) => d.room).toSet().toList();
      final deviceTypes = devices.map((d) => d.deviceType).toSet().toList();

      // Calculate total power consumption
      final totalPower = devices.fold<double>(0, (total, d) {
        return total + (d.powerConsumption ?? 0);
      });

      // Devices by room
      final devicesByRoom = <String, int>{};
      for (final device in devices) {
        devicesByRoom[device.room] = (devicesByRoom[device.room] ?? 0) + 1;
      }

      // Devices by type
      final devicesByType = <String, int>{};
      for (final device in devices) {
        devicesByType[device.deviceType] =
            (devicesByType[device.deviceType] ?? 0) + 1;
      }

      return {
        'totalDevices': totalDevices,
        'activeDevices': activeDevices,
        'inactiveDevices': totalDevices - activeDevices,
        'totalRooms': rooms.length,
        'totalDeviceTypes': deviceTypes.length,
        'totalPowerConsumption': totalPower,
        'devicesByRoom': devicesByRoom,
        'devicesByType': devicesByType,
        'rooms': rooms,
        'deviceTypes': deviceTypes,
      };
    } catch (e) {
      throw Exception('Failed to get device stats: $e');
    }
  }

  /// Retrieves a timeline of user activities.
  ///
  /// Currently mocks a timeline based on device creation dates.
  /// [userId]: The user's ID.
  /// Returns a list of activity maps.
  Future<List<Map<String, dynamic>>> getUserActivityTimeline(
      String userId) async {
    try {
      // This would typically query an activities collection
      // For now, we'll return a mock timeline based on device creation
      final devices = await getUserDevices(userId);

      return devices.map((device) {
        return {
          'type': 'device_added',
          'title': 'Device Added',
          'description': 'Added ${device.name} to ${device.room}',
          'timestamp': device.createdAt,
          'deviceId': device.id,
          'deviceName': device.name,
        };
      }).toList();
    } catch (e) {
      throw Exception('Failed to get activity timeline: $e');
    }
  }

  // ========== BATCH OPERATIONS ==========

  /// Imports a list of devices using a batch write.
  ///
  /// [userId]: The user's ID.
  /// [devices]: The list of [Device] objects to import.
  Future<void> importDevices(String userId, List<Device> devices) async {
    try {
      final batch = _firestore.batch();

      for (final device in devices) {
        final docRef = getUserDevicesCollection(userId).doc(device.id);
        batch.set(docRef, device.toMap());
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to import devices: $e');
    }
  }

  /// Deletes multiple devices in a single batch operation.
  ///
  /// [userId]: The user's ID.
  /// [deviceIds]: A list of device IDs to delete.
  Future<void> deleteMultipleDevices(
      String userId, List<String> deviceIds) async {
    try {
      final batch = _firestore.batch();

      for (final deviceId in deviceIds) {
        final docRef = getUserDevicesCollection(userId).doc(deviceId);
        batch.delete(docRef);
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to delete multiple devices: $e');
    }
  }

  // ========== SEARCH & FILTER ==========

  /// Searches for devices matching a query string.
  ///
  /// Checks against name, room, and device type.
  /// [userId]: The user's ID.
  /// [query]: The search string.
  Future<List<Device>> searchDevices(String userId, String query) async {
    try {
      final devices = await getUserDevices(userId);

      return devices.where((device) {
        final searchableText =
            '${device.name} ${device.room} ${device.deviceType}'.toLowerCase();
        return searchableText.contains(query.toLowerCase());
      }).toList();
    } catch (e) {
      throw Exception('Failed to search devices: $e');
    }
  }

  /// Fetches devices based on multiple advanced filters.
  ///
  /// [userId]: The user's ID (required).
  /// [room]: Filter by room name.
  /// [deviceType]: Filter by device type.
  /// [isActive]: Filter by active status.
  /// [limit]: Limit the number of results.
  Future<List<Device>> getFilteredDevices({
    required String userId,
    String? room,
    String? deviceType,
    bool? isActive,
    int? limit,
  }) async {
    try {
      Query query = getUserDevicesCollection(userId);

      // Apply filters
      if (room != null && room.isNotEmpty) {
        query = query.where('room', isEqualTo: room);
      }

      if (deviceType != null && deviceType.isNotEmpty) {
        query = query.where('deviceType', isEqualTo: deviceType);
      }

      if (isActive != null) {
        query = query.where('isActive', isEqualTo: isActive);
      }

      // Apply ordering and limit
      query = query.orderBy('createdAt', descending: true);

      if (limit != null) {
        query = query.limit(limit);
      }

      final querySnapshot = await query.get();

      return querySnapshot.docs
          .map((doc) => Device.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to get filtered devices: $e');
    }
  }

  // ========== BACKUP & RESTORE ==========

  /// Exports all user data (profile, devices, settings, stats) to specific map structure.
  ///
  /// Useful for backups or data portability.
  /// [userId]: The user's ID.
  Future<Map<String, dynamic>> exportUserData(String userId) async {
    try {
      final user = await getUserById(userId);
      final devices = await getUserDevices(userId);
      final settings = await getUserSettings(userId);
      final stats = await getUserDeviceStats(userId);

      return {
        'exportedAt': DateTime.now().toIso8601String(),
        'user': user?.toMap(),
        'devices': devices.map((d) => d.toMap()).toList(),
        'settings': settings?.toMap(),
        'statistics': stats,
        'version': '1.0.0',
      };
    } catch (e) {
      throw Exception('Failed to export user data: $e');
    }
  }

  /// Restores user data from a backup map.
  ///
  /// [userId]: The user's ID.
  /// [backupData]: The map containing devices, settings, etc.
  Future<void> importUserData(
      String userId, Map<String, dynamic> backupData) async {
    try {
      // Import devices
      if (backupData['devices'] != null) {
        final devices = (backupData['devices'] as List)
            .map((data) => Device.fromMap(data as Map<String, dynamic>))
            .toList();

        await importDevices(userId, devices);
      }

      // Import settings
      if (backupData['settings'] != null) {
        final settings =
            AppSettings.fromMap(backupData['settings'] as Map<String, dynamic>);
        await saveUserSettings(settings);
      }
    } catch (e) {
      throw Exception('Failed to import user data: $e');
    }
  }

  // ========== NOTIFICATIONS ==========

  /// Returns a real-time stream of user notifications, ordered by timestamp.
  ///
  /// [userId]: The user's ID.
  Stream<List<AppNotification>> getUserNotificationsStream(String userId) {
    return usersCollection
        .doc(userId)
        .collection('notifications')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AppNotification.fromMap(doc.id, doc.data()))
            .toList());
  }

  /// Marks a specific notification as read.
  ///
  /// [userId]: The user's ID.
  /// [notificationId]: The ID of the notification.
  Future<void> markNotificationAsRead(
      String userId, String notificationId) async {
    await usersCollection
        .doc(userId)
        .collection('notifications')
        .doc(notificationId)
        .update({'isRead': true});
  }

  /// Adds a new notification for the user.
  ///
  /// [userId]: The user's ID.
  /// [title]: The notification title.
  /// [message]: The notification body.
  Future<void> addNotification(
      String userId, String title, String message) async {
    await usersCollection.doc(userId).collection('notifications').add({
      'title': title,
      'message': message,
      'timestamp': Timestamp.now(),
      'isRead': false,
    });
  }
}
