// models/app_settings.dart
class AppSettings {
  final String userId;
  final bool pushNotifications;
  final bool emailNotifications;
  final bool smsNotifications;
  final bool autoBackup;
  final int backupFrequency; // in days
  final bool dataUsageTracking;
  final bool crashReporting;
  final bool analyticsEnabled;
  final String temperatureUnit; // 'celsius' or 'fahrenheit'
  final String distanceUnit; // 'metric' or 'imperial'
  final String timeFormat; // '12h' or '24h'
  final String dateFormat; // 'dd/mm/yyyy', 'mm/dd/yyyy', etc.
  final bool locationServices;
  final bool bluetoothAutoConnect;
  final bool wifiAutoConnect;
  final Map<String, dynamic> customSettings;
  final DateTime createdAt;
  final DateTime updatedAt;

  AppSettings({
    required this.userId,
    this.pushNotifications = true,
    this.emailNotifications = true,
    this.smsNotifications = false,
    this.autoBackup = true,
    this.backupFrequency = 7,
    this.dataUsageTracking = true,
    this.crashReporting = true,
    this.analyticsEnabled = true,
    this.temperatureUnit = 'celsius',
    this.distanceUnit = 'metric',
    this.timeFormat = '24h',
    this.dateFormat = 'dd/mm/yyyy',
    this.locationServices = true,
    this.bluetoothAutoConnect = true,
    this.wifiAutoConnect = true,
    this.customSettings = const {},
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'pushNotifications': pushNotifications,
      'emailNotifications': emailNotifications,
      'smsNotifications': smsNotifications,
      'autoBackup': autoBackup,
      'backupFrequency': backupFrequency,
      'dataUsageTracking': dataUsageTracking,
      'crashReporting': crashReporting,
      'analyticsEnabled': analyticsEnabled,
      'temperatureUnit': temperatureUnit,
      'distanceUnit': distanceUnit,
      'timeFormat': timeFormat,
      'dateFormat': dateFormat,
      'locationServices': locationServices,
      'bluetoothAutoConnect': bluetoothAutoConnect,
      'wifiAutoConnect': wifiAutoConnect,
      'customSettings': customSettings,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      userId: map['userId'],
      pushNotifications: map['pushNotifications'] ?? true,
      emailNotifications: map['emailNotifications'] ?? true,
      smsNotifications: map['smsNotifications'] ?? false,
      autoBackup: map['autoBackup'] ?? true,
      backupFrequency: map['backupFrequency'] ?? 7,
      dataUsageTracking: map['dataUsageTracking'] ?? true,
      crashReporting: map['crashReporting'] ?? true,
      analyticsEnabled: map['analyticsEnabled'] ?? true,
      temperatureUnit: map['temperatureUnit'] ?? 'celsius',
      distanceUnit: map['distanceUnit'] ?? 'metric',
      timeFormat: map['timeFormat'] ?? '24h',
      dateFormat: map['dateFormat'] ?? 'dd/mm/yyyy',
      locationServices: map['locationServices'] ?? true,
      bluetoothAutoConnect: map['bluetoothAutoConnect'] ?? true,
      wifiAutoConnect: map['wifiAutoConnect'] ?? true,
      customSettings: map['customSettings'] ?? {},
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  AppSettings copyWith({
    String? userId,
    bool? pushNotifications,
    bool? emailNotifications,
    bool? smsNotifications,
    bool? autoBackup,
    int? backupFrequency,
    bool? dataUsageTracking,
    bool? crashReporting,
    bool? analyticsEnabled,
    String? temperatureUnit,
    String? distanceUnit,
    String? timeFormat,
    String? dateFormat,
    bool? locationServices,
    bool? bluetoothAutoConnect,
    bool? wifiAutoConnect,
    Map<String, dynamic>? customSettings,
  }) {
    return AppSettings(
      userId: userId ?? this.userId,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      emailNotifications: emailNotifications ?? this.emailNotifications,
      smsNotifications: smsNotifications ?? this.smsNotifications,
      autoBackup: autoBackup ?? this.autoBackup,
      backupFrequency: backupFrequency ?? this.backupFrequency,
      dataUsageTracking: dataUsageTracking ?? this.dataUsageTracking,
      crashReporting: crashReporting ?? this.crashReporting,
      analyticsEnabled: analyticsEnabled ?? this.analyticsEnabled,
      temperatureUnit: temperatureUnit ?? this.temperatureUnit,
      distanceUnit: distanceUnit ?? this.distanceUnit,
      timeFormat: timeFormat ?? this.timeFormat,
      dateFormat: dateFormat ?? this.dateFormat,
      locationServices: locationServices ?? this.locationServices,
      bluetoothAutoConnect: bluetoothAutoConnect ?? this.bluetoothAutoConnect,
      wifiAutoConnect: wifiAutoConnect ?? this.wifiAutoConnect,
      customSettings: customSettings ?? this.customSettings,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  // Default settings for new users
  static AppSettings defaultSettings(String userId) {
    return AppSettings(
      userId: userId,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  // Convert temperature based on user preference
  double convertTemperature(double celsius) {
    if (temperatureUnit == 'fahrenheit') {
      return (celsius * 9 / 5) + 32;
    }
    return celsius;
  }

  // Get temperature unit symbol
  String get temperatureSymbol {
    return temperatureUnit == 'celsius' ? '°C' : '°F';
  }

  // Convert distance based on user preference
  double convertDistance(double kilometers) {
    if (distanceUnit == 'imperial') {
      return kilometers * 0.621371; // Convert to miles
    }
    return kilometers;
  }

  // Get distance unit symbol
  String get distanceSymbol {
    return distanceUnit == 'metric' ? 'km' : 'mi';
  }

  // Format time based on user preference
  String formatTime(DateTime time) {
    if (timeFormat == '12h') {
      final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
      final period = time.hour < 12 ? 'AM' : 'PM';
      return '$hour:${time.minute.toString().padLeft(2, '0')} $period';
    }
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  // Format date based on user preference
  String formatDate(DateTime date) {
    switch (dateFormat) {
      case 'mm/dd/yyyy':
        return '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';
      case 'yyyy-mm-dd':
        return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      case 'dd-mm-yyyy':
        return '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';
      default: // 'dd/mm/yyyy'
        return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    }
  }

  // Check if any notifications are enabled
  bool get hasAnyNotificationsEnabled {
    return pushNotifications || emailNotifications || smsNotifications;
  }

  // Get all notification types that are enabled
  List<String> get enabledNotificationTypes {
    final types = <String>[];
    if (pushNotifications) types.add('push');
    if (emailNotifications) types.add('email');
    if (smsNotifications) types.add('sms');
    return types;
  }

  // Validate settings
  bool validate() {
    if (backupFrequency < 1 || backupFrequency > 30) return false;
    if (!['celsius', 'fahrenheit'].contains(temperatureUnit)) return false;
    if (!['metric', 'imperial'].contains(distanceUnit)) return false;
    if (!['12h', '24h'].contains(timeFormat)) return false;
    if (!['dd/mm/yyyy', 'mm/dd/yyyy', 'yyyy-mm-dd', 'dd-mm-yyyy']
        .contains(dateFormat)) {
      return false;
    }
    return true;
  }

  @override
  String toString() {
    return 'AppSettings{'
        'userId: $userId, '
        'pushNotifications: $pushNotifications, '
        'emailNotifications: $emailNotifications, '
        'temperatureUnit: $temperatureUnit, '
        'distanceUnit: $distanceUnit, '
        'timeFormat: $timeFormat'
        '}';
  }
}
