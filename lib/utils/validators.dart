// utils/validators.dart
/// Comprehensive validation utilities for form fields and data.
///
/// Includes validators for emails, passwords, usernames, phone numbers,
/// dates, addresses, and other common input types.
class Validators {
  /// Validates that a string is not null or empty.
  static String? requiredField(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validates email format using Regex.
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9.!#$%&’*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)*$',
      caseSensitive: false,
    );

    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }

    // Additional checks for common email issues
    if (value.contains('..')) {
      return 'Email cannot contain consecutive dots';
    }

    if (value.startsWith('.') || value.endsWith('.')) {
      return 'Email cannot start or end with a dot';
    }

    return null;
  }

  /// Validates password strength (min length, common weak passwords).
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }

    if (value.length > 128) {
      return 'Password cannot exceed 128 characters';
    }

    // Check for common weak passwords
    final weakPasswords = [
      'password',
      '123456',
      '12345678',
      '123456789',
      '1234567890',
      'qwerty',
      'abc123',
      'password1',
      'admin',
      'welcome'
    ];

    if (weakPasswords.contains(value.toLowerCase())) {
      return 'Please choose a stronger password';
    }

    return null;
  }

  /// Checks if two password fields match.
  static String? confirmPassword(String? value, String originalPassword) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }

    if (value != originalPassword) {
      return 'Passwords do not match';
    }

    return null;
  }

  /// Validates username (alphanumeric, underscores, reserved names).
  static String? validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return 'Username is required';
    }

    if (value.length < 3) {
      return 'Username must be at least 3 characters';
    }

    if (value.length > 20) {
      return 'Username cannot exceed 20 characters';
    }

    final usernameRegex = RegExp(r'^[a-zA-Z0-9_]+$');
    if (!usernameRegex.hasMatch(value)) {
      return 'Username can only contain letters, numbers and underscores';
    }

    // Check for reserved usernames
    final reservedUsernames = [
      'admin',
      'administrator',
      'root',
      'system',
      'support',
      'help',
      'contact',
      'info',
      'test',
      'demo'
    ];

    if (reservedUsernames.contains(value.toLowerCase())) {
      return 'This username is not available';
    }

    return null;
  }

  /// Validates phone number format and length.
  static String? validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }

    // Remove any non-digit characters for validation
    final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');

    if (digitsOnly.length < 7) {
      return 'Phone number must be at least 7 digits';
    }

    if (digitsOnly.length > 15) {
      return 'Phone number cannot exceed 15 digits';
    }

    // Basic format check (adjust based on country requirements)
    final phoneRegex = RegExp(r'^[0-9]{7,15}$');
    if (!phoneRegex.hasMatch(digitsOnly)) {
      return 'Please enter a valid phone number';
    }

    return null;
  }

  /// Validates names (letters, spaces, basic punctuation).
  static String? validateName(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }

    if (value.length < 2) {
      return '$fieldName must be at least 2 characters';
    }

    if (value.length > 50) {
      return '$fieldName cannot exceed 50 characters';
    }

    final nameRegex = RegExp(
        r"^[a-zA-ZàáâäãåąčćęèéêëėįìíîïłńòóôöõøùúûüųūÿýżźñçčšžÀÁÂÄÃÅĄĆČĖĘÈÉÊËÌÍÎÏĮŁŃÒÓÔÖÕØÙÚÛÜŲŪŸÝŻŹÑßÇŒÆČŠŽ∂ð ,.'-]+$");
    if (!nameRegex.hasMatch(value)) {
      return '$fieldName can only contain letters and basic punctuation';
    }

    return null;
  }

  // Date of birth validation
  static String? validateDateOfBirth(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Date of birth is optional
    }

    try {
      final date = DateTime.parse(value);
      final now = DateTime.now();

      if (date.isAfter(now)) {
        return 'Date of birth cannot be in the future';
      }

      final age = now.year - date.year;
      if (age < 13) {
        return 'You must be at least 13 years old';
      }

      if (age > 120) {
        return 'Please enter a valid date of birth';
      }
    } catch (e) {
      return 'Please enter a valid date';
    }

    return null;
  }

  // Address validation
  static String? validateAddress(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Address is optional
    }

    if (value.length < 5) {
      return 'Address must be at least 5 characters';
    }

    if (value.length > 200) {
      return 'Address cannot exceed 200 characters';
    }

    // Check for suspicious patterns (too many special characters)
    final specialCharCount =
        RegExp(r'[!@#$%^&*()_+\-=\[\]{};:"\\|,.<>/?]').allMatches(value).length;
    if (specialCharCount > 10) {
      return 'Address contains too many special characters';
    }
    return null;
  }

  // Custom validation for any field with min/max length
  static String? validateLength(String? value, String fieldName,
      {int min = 0, int max = 255}) {
    if (value == null || value.isEmpty) {
      if (min > 0) return '$fieldName is required';
      return null;
    }

    if (value.length < min) {
      return '$fieldName must be at least $min characters';
    }

    if (value.length > max) {
      return '$fieldName cannot exceed $max characters';
    }

    return null;
  }

  // Numeric validation
  static String? validateNumeric(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return null; // Optional field
    }

    if (double.tryParse(value) == null) {
      return '$fieldName must be a valid number';
    }

    return null;
  }

  // URL validation
  static String? validateUrl(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Optional field
    }

    final urlRegex = RegExp(
      r'^(https?:\/\/)?' // protocol
      r'((([a-z\d]([a-z\d-]*[a-z\d])*)\.)+[a-z]{2,}|' // domain name
      r'((\d{1,3}\.){3}\d{1,3}))' // OR ip (v4) address
      r'(\:\d+)?(\/[-a-z\d%_.~+]*)*' // port and path
      r'(\?[;&a-z\d%_.~+=-]*)?' // query string
      r'(\#[-a-z\d_]*)?$', // fragment locator
      caseSensitive: false,
    );

    if (!urlRegex.hasMatch(value)) {
      return 'Please enter a valid URL';
    }

    return null;
  }

  // IP address validation
  static String? validateIPAddress(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Optional field
    }

    final ipRegex = RegExp(
      r'^((25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$',
    );

    if (!ipRegex.hasMatch(value)) {
      return 'Please enter a valid IP address';
    }

    return null;
  }

  // MAC address validation
  static String? validateMACAddress(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Optional field
    }

    final macRegex = RegExp(
      r'^([0-9A-Fa-f]{2}[:-]){5}([0-9A-Fa-f]{2})$',
    );

    if (!macRegex.hasMatch(value)) {
      return 'Please enter a valid MAC address (format: AA:BB:CC:DD:EE:FF)';
    }

    return null;
  }

  /// Runs multiple validations on a form map.
  ///
  /// Returns a map of field names to error messages (if any).
  static Map<String, String> validateForm(Map<String, dynamic> formData) {
    final errors = <String, String>{};

    for (final entry in formData.entries) {
      final field = entry.key;
      final value = entry.value;

      String? error;

      switch (field) {
        case 'email':
          error = validateEmail(value);
          break;
        case 'password':
          error = validatePassword(value);
          break;
        case 'username':
          error = validateUsername(value);
          break;
        case 'firstname':
          error = validateName(value, 'First name');
          break;
        case 'lastname':
          error = validateName(value, 'Last name');
          break;
        case 'phone':
          error = validatePhoneNumber(value);
          break;
        case 'dateOfBirth':
          error = validateDateOfBirth(value);
          break;
        case 'address':
          error = validateAddress(value);
          break;
      }

      if (error != null) {
        errors[field] = error;
      }
    }

    return errors;
  }

  /// Removes extra whitespace and potentially dangerous characters.
  static String sanitizeInput(String input) {
    return input
        .trim()
        .replaceAll(
            RegExp(r'\s+'), ' ') // Replace multiple spaces with single space
        .replaceAll(
            RegExp(r'[<>]'), ''); // Remove potentially dangerous characters
  }

  // Check if string contains only numbers
  static bool isNumeric(String str) {
    return double.tryParse(str) != null;
  }

  // Check if string contains only letters
  static bool isAlphabetic(String str) {
    return RegExp(r'^[a-zA-Z]+$').hasMatch(str);
  }

  // Check if string is alphanumeric
  static bool isAlphanumeric(String str) {
    return RegExp(r'^[a-zA-Z0-9]+$').hasMatch(str);
  }
}
