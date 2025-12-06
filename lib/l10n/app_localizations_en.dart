// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Smart Home Automation';

  @override
  String get welcome => 'Welcome';

  @override
  String welcomeBack(String name) {
    return 'Welcome back, $name';
  }

  @override
  String get login => 'Login';

  @override
  String get signup => 'Sign Up';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get firstName => 'First Name';

  @override
  String get lastName => 'Last Name';

  @override
  String get username => 'Username';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get dateOfBirth => 'Date of Birth';

  @override
  String get gender => 'Gender';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get address => 'Address';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get security => 'Security';

  @override
  String get changePassword => 'Change Password';

  @override
  String get currentPassword => 'Current Password';

  @override
  String get newPassword => 'New Password';

  @override
  String get language => 'Language';

  @override
  String get helpSupport => 'Help & Support';

  @override
  String get logout => 'Logout';

  @override
  String get devices => 'Devices';

  @override
  String get addDevice => 'Add Device';

  @override
  String get deviceName => 'Device Name';

  @override
  String get room => 'Room';

  @override
  String get deviceType => 'Device Type';

  @override
  String get submit => 'Submit';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get update => 'Update';

  @override
  String get createAccount => 'Create Account';

  @override
  String get fillDetails => 'Fill in your details to get started';

  @override
  String get personalInfo => 'Personal Information';

  @override
  String get accountInfo => 'Account Information';

  @override
  String get additionalInfo => 'Additional Information';

  @override
  String get agreeTerms => 'I agree to the terms and conditions';

  @override
  String get noDevices => 'No devices yet';

  @override
  String get addFirstDevice => 'Add your first device to get started';

  @override
  String get configureDevice => 'Configure your smart device';

  @override
  String get roomLocation => 'Room Location';

  @override
  String get customRoom => 'Custom Room Name';

  @override
  String get customDeviceType => 'Custom Device Type';

  @override
  String get deviceAdded => 'Device added successfully!';

  @override
  String get profileUpdated => 'Profile updated successfully';

  @override
  String get passwordChanged => 'Password changed successfully';

  @override
  String get errorOccurred => 'An error occurred';

  @override
  String get tryAgain => 'Please try again';

  @override
  String requiredField(String field) {
    return '$field is required';
  }

  @override
  String get invalidEmail => 'Please enter a valid email';

  @override
  String get weakPassword => 'Password must be at least 6 characters';

  @override
  String get passwordsDontMatch => 'Passwords don\'t match';

  @override
  String get usernameExists => 'Username already exists';

  @override
  String get invalidCredentials => 'Invalid credentials';

  @override
  String get noUserFound => 'No user found with this email';

  @override
  String get notificationSettings => 'Notification Settings';

  @override
  String get pushNotifications => 'Push Notifications';

  @override
  String get pushNotificationsSubtitle =>
      'Receive push notifications on your device';

  @override
  String get emailNotifications => 'Email Notifications';

  @override
  String get emailNotificationsSubtitle => 'Receive notifications via email';

  @override
  String get smsNotifications => 'SMS Notifications';

  @override
  String get smsNotificationsSubtitle => 'Receive notifications via SMS';

  @override
  String get unitPreferences => 'Unit Preferences';

  @override
  String get temperatureUnit => 'Temperature Unit';

  @override
  String get celsius => 'Celsius';

  @override
  String get fahrenheit => 'Fahrenheit';

  @override
  String get distanceUnit => 'Distance Unit';

  @override
  String get metric => 'Metric';

  @override
  String get imperial => 'Imperial';

  @override
  String get timeFormat => 'Time Format';

  @override
  String get dateFormat => 'Date Format';

  @override
  String get privacySettings => 'Privacy Settings';

  @override
  String get dataUsageTracking => 'Data Usage Tracking';

  @override
  String get dataUsageTrackingSubtitle =>
      'Help improve the app by sharing usage data';

  @override
  String get crashReporting => 'Crash Reporting';

  @override
  String get analytics => 'Analytics';

  @override
  String get analyticsSubtitle => 'Help us understand how you use the app';

  @override
  String get locationServices => 'Location Services';

  @override
  String get locationServicesSubtitle =>
      'Allow the app to access your location';

  @override
  String get selectTheme => 'Select Theme';

  @override
  String get systemDefault => 'System Default';

  @override
  String get lightTheme => 'Light Theme';

  @override
  String get darkTheme => 'Dark Theme';

  @override
  String get resetSettings => 'Reset Settings';

  @override
  String get reset => 'Reset';

  @override
  String get settingsReset => 'Settings reset to default';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get accountDeletionNotImplemented =>
      'Account deletion feature not implemented yet';

  @override
  String get confirm => 'Confirm';

  @override
  String get couldNotLaunchEmail => 'Could not launch email app';

  @override
  String failedToChangeLanguage(Object error) {
    return 'Failed to change language: $error';
  }

  @override
  String get english => 'English';

  @override
  String get french => 'French';

  @override
  String get spanish => 'Spanish';

  @override
  String get arabic => 'Arabic';

  @override
  String get german => 'German';

  @override
  String languageChangedTo(String language) {
    return 'Language changed to $language';
  }

  @override
  String errorChangingPassword(Object error) {
    return 'Error changing password: $error';
  }

  @override
  String get crashReportingSubtitle =>
      'Automatically report crashes to help fix issues';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get appSettings => 'App Settings';

  @override
  String get notifications => 'Notifications';

  @override
  String get unitsAndFormat => 'Units & Format';

  @override
  String get privacyAndData => 'Privacy & Data';

  @override
  String get privacyAndDataSubtitle => 'Control your privacy settings';

  @override
  String get support => 'Support';

  @override
  String get reportBug => 'Report a Bug';

  @override
  String get rateApp => 'Rate the App';

  @override
  String get shareApp => 'Share App';

  @override
  String get about => 'About';

  @override
  String get appVersion => 'App Version';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get account => 'Account';

  @override
  String get resetSettingsSubtitle => 'Restore all settings to default';

  @override
  String get areYouSureReset =>
      'Are you sure you want to reset all settings to their default values? This action cannot be undone.';

  @override
  String get areYouSureDelete =>
      'Are you sure you want to delete your account? This action cannot be undone and all your data will be permanently lost.';

  @override
  String get unknownCountry => 'Unknown Country';
}
