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
  String welcomeBack(Object name) {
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
  String requiredField(Object field) {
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
}
