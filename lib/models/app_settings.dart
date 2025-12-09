// models/app_settings.dart
/// Represents user-configurable application settings.
///
/// Stores preferences for notifications, units, backup, privacy, and connectivity.
class AppSettings {
  /// The ID of the user these settings belong to.
  final String userId;

  /// Whether to receive push notifications.
  final bool pushNotifications;

  /// Whether to receive email notifications.
  final bool emailNotifications;

  /// Whether to receive SMS notifications.
  final bool smsNotifications;

  /// Whether to automatically backup data.
  final bool autoBackup;

  /// Frequency of auto-backups in days.
  final int backupFrequency; // in days

  /// Whether to track data usage.
  final bool dataUsageTracking;

  /// Whether to send crash reports.
  final bool crashReporting;

  /// Whether to enable usage analytics.
  final bool analyticsEnabled;

  /// Preferred temperature unit ('celsius' or 'fahrenheit').
  final String temperatureUnit; // 'celsius' or 'fahrenheit'

  /// Preferred distance unit ('metric' or 'imperial').
  final String distanceUnit; // 'metric' or 'imperial'

  /// Preferred time format ('12h' or '24h').
  final String timeFormat; // '12h' or '24h'

  /// Preferred date format (e.g., 'dd/mm/yyyy').
  final String dateFormat; // 'dd/mm/yyyy', 'mm/dd/yyyy', etc.

  /// Whether to enable location-based features.
  final bool locationServices;

  /// Whether to automatically connect to known Bluetooth devices.
  final bool bluetoothAutoConnect;

  /// Whether to automatically connect to known WiFi networks.
  final bool wifiAutoConnect;

  /// Key-value pairs for any additional custom settings.
  final Map<String, dynamic> customSettings;

  /// Timestamp when settings were created.
  final DateTime createdAt;

  /// Timestamp when settings were last updated.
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

  /// Converts the [AppSettings] instance to a JSON map.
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

  /// Creates an [AppSettings] instance from a JSON map.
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

  /// Creates a copy of this instance with updated fields.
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

  /// Returns default settings for a new user.
  static AppSettings defaultSettings(String userId) {
    return AppSettings(
      userId: userId,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  /// Converts temperature value based on the user's unit preference.
  double convertTemperature(double celsius) {
    if (temperatureUnit == 'fahrenheit') {
      return (celsius * 9 / 5) + 32;
    }
    return celsius;
  }

  /// Returns the symbol for the current temperature unit (°C or °F).
  String get temperatureSymbol {
    return temperatureUnit == 'celsius' ? '°C' : '°F';
  }

  /// Converts distance value based on the user's unit preference.
  double convertDistance(double kilometers) {
    if (distanceUnit == 'imperial') {
      return kilometers * 0.621371; // Convert to miles
    }
    return kilometers;
  }

  /// Returns the symbol for the current distance unit (km or mi).
  String get distanceSymbol {
    return distanceUnit == 'metric' ? 'km' : 'mi';
  }

  /// Formats a time according to the user's preference (12h or 24h).
  String formatTime(DateTime time) {
    if (timeFormat == '12h') {
      final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
      final period = time.hour < 12 ? 'AM' : 'PM';
      return '$hour:${time.minute.toString().padLeft(2, '0')} $period';
    }
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  /// Formats a date according to the user's preference.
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
