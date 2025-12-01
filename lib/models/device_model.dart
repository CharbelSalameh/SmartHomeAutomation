import 'package:flutter/material.dart';

// models/device_model.dart (enhanced)
class Device {
  final String id;
  final String name;
  final String room;
  final String deviceType;
  final String userId;
  final String? addressId; // Added to link device to an address
  final bool isActive;
  final double? powerConsumption;
  final String? ipAddress;
  final String? macAddress;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isCustomRoom;
  final bool isCustomDeviceType;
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

class RoomType {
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

class DeviceType {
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
