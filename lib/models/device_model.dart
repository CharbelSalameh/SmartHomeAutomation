import 'package:flutter/material.dart';

// models/device_model.dart (enhanced)
/// Represents a smart home device in the application.
///
/// This model holds all the information about a device, including its
/// unique identifier, name, type, location, and current state.
class Device {
  /// Unique identifier for the device (from Firestore).
  final String id;

  /// Human-readable name of the device (e.g., "Living Room Lamp").
  final String name;

  /// The room where the device is located.
  final String room;

  /// The type of device (e.g., "Light", "Thermostat").
  final String deviceType;

  /// The ID of the user who owns this device.
  final String userId;

  /// Optional ID of the address associated with this device.
  final String? addressId;

  /// Whether the device is currently active/on.
  final bool isActive;

  /// Current power consumption in Watts, if applicable.
  final double? powerConsumption;

  /// Local IP address of the device for direct communication.
  final String? ipAddress;

  /// MAC address of the device for identification.
  final String? macAddress;

  /// Timestamp when the device was added.
  final DateTime createdAt;

  /// Timestamp when the device details were last updated.
  final DateTime updatedAt;

  /// Whether the room name is a custom user entry.
  final bool isCustomRoom;

  /// Whether the device type is a custom user entry.
  final bool isCustomDeviceType;

  /// Additional device-specific settings (e.g., brightness, color).
  final Map<String, dynamic>? settings;

  Device({
    required this.id,
    required this.name,
    required this.room,
    required this.deviceType,
    required this.userId,
    this.addressId,
    this.isActive = false,
    this.powerConsumption,
    this.ipAddress,
    this.macAddress,
    required this.createdAt,
    required this.updatedAt,
    this.isCustomRoom = false,
    this.isCustomDeviceType = false,
    this.settings,
  });

  /// Converts the [Device] instance to a JSON map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'room': room,
      'deviceType': deviceType,
      'userId': userId,
      'addressId': addressId,
      'isActive': isActive,
      'powerConsumption': powerConsumption,
      'ipAddress': ipAddress,
      'macAddress': macAddress,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isCustomRoom': isCustomRoom,
      'isCustomDeviceType': isCustomDeviceType,
      'settings': settings ?? {},
    };
  }

  /// Creates a [Device] instance from a JSON map.
  factory Device.fromMap(Map<String, dynamic> map) {
    return Device(
      id: map['id'],
      name: map['name'],
      room: map['room'],
      deviceType: map['deviceType'],
      userId: map['userId'],
      addressId: map['addressId'],
      isActive: map['isActive'] ?? false,
      powerConsumption: map['powerConsumption'],
      ipAddress: map['ipAddress'],
      macAddress: map['macAddress'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
      isCustomRoom: map['isCustomRoom'] ?? false,
      isCustomDeviceType: map['isCustomDeviceType'] ?? false,
      settings: map['settings'],
    );
  }

  /// Creates a copy of this instance with updated fields.
  Device copyWith({
    String? name,
    String? room,
    String? deviceType,
    String? addressId,
    bool? isActive,
    double? powerConsumption,
    String? ipAddress,
    String? macAddress,
    bool? isCustomRoom,
    bool? isCustomDeviceType,
    Map<String, dynamic>? settings,
  }) {
    return Device(
      id: id,
      name: name ?? this.name,
      room: room ?? this.room,
      deviceType: deviceType ?? this.deviceType,
      userId: userId,
      addressId: addressId ?? this.addressId,
      isActive: isActive ?? this.isActive,
      powerConsumption: powerConsumption ?? this.powerConsumption,
      ipAddress: ipAddress ?? this.ipAddress,
      macAddress: macAddress ?? this.macAddress,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      isCustomRoom: isCustomRoom ?? this.isCustomRoom,
      isCustomDeviceType: isCustomDeviceType ?? this.isCustomDeviceType,
      settings: settings ?? this.settings,
    );
  }
}

/// Helper class for predefined room types and icons.
class RoomType {
  /// List of standard room names available in the app.
  static const List<String> predefinedRooms = [
    'Living Room',
    'Bedroom',
    'Kitchen',
    'Bathroom',
    'Office',
    'Garage',
    'Garden',
    'Dining Room',
    'Hallway',
    'Balcony',
    'Other',
  ];

  /// Mapping of room names to their corresponding emoji icons.
  static Map<String, String> get roomIcons {
    return {
      'Living Room': '🛋️',
      'Bedroom': '🛏️',
      'Kitchen': '👨‍🍳',
      'Bathroom': '🚿',
      'Office': '💻',
      'Garage': '🚗',
      'Garden': '🌳',
      'Dining Room': '🍽️',
      'Hallway': '🚪',
      'Balcony': '🏞️',
      'Other': '🏠',
    };
  }
}

/// Helper class for predefined device types and generic icons.
class DeviceType {
  /// List of standard device types available in the app.
  static const List<String> predefinedTypes = [
    'Light',
    'Thermostat',
    'Security Camera',
    'Smart Plug',
    'Door Lock',
    'Sensor',
    'Speaker',
    'TV',
    'Refrigerator',
    'Washing Machine',
    'Air Conditioner',
    'Robot Vacuum',
    'Smart Blinds',
    'Sprinkler System',
    'Other',
  ];

  /// Mapping of device types to their corresponding icons and colors.
  static Map<String, Map<String, dynamic>> get deviceIcons {
    return {
      'Light': {'icon': '💡', 'color': Colors.amber},
      'Thermostat': {'icon': '🌡️', 'color': Colors.red},
      'Security Camera': {'icon': '📷', 'color': Colors.blue},
      'Smart Plug': {'icon': '🔌', 'color': Colors.green},
      'Door Lock': {'icon': '🔒', 'color': Colors.grey},
      'Sensor': {'icon': '📡', 'color': Colors.purple},
      'Speaker': {'icon': '🔊', 'color': Colors.orange},
      'TV': {'icon': '📺', 'color': Colors.blueGrey},
      'Refrigerator': {'icon': '❄️', 'color': Colors.cyan},
      'Washing Machine': {'icon': '🧼', 'color': Colors.lightBlue},
      'Air Conditioner': {'icon': '❄️', 'color': Colors.blue},
      'Robot Vacuum': {'icon': '🤖', 'color': Colors.deepPurple},
      'Smart Blinds': {'icon': '🪟', 'color': Colors.brown},
      'Sprinkler System': {'icon': '💦', 'color': Colors.teal},
      'Other': {'icon': '⚙️', 'color': Colors.orange},
    };
  }
}
