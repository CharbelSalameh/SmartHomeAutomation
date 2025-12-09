// utils/helpers.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smarthomeautomation/utils/constants.dart';
import '../l10n/app_localizations.dart';

/// Collection of utility functions for common UI and data processing tasks.
///
/// Includes date formatting, string manipulation, and global UI feedback (SnackBars/Dialogs).
class Helpers {
  /// Formats a [DateTime] object into a string.
  ///
  /// [format]: The pattern to use (default: 'yyyy-MM-dd').
  static String formatDate(DateTime date, {String format = 'yyyy-MM-dd'}) {
    return DateFormat(format).format(date);
  }

  /// Parses a string into a [DateTime] object.
  ///
  /// Returns `null` if parsing fails.
  static DateTime? parseDate(String dateString,
      {String format = 'yyyy-MM-dd'}) {
    try {
      return DateFormat(format).parse(dateString);
    } catch (e) {
      return null;
    }
  }

  /// Extracts initials from a full name (e.g., "John Doe" -> "JD").
  static String getInitials(String name) {
    final names = name.split(' ');
    if (names.length > 1) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    } else if (name.isNotEmpty) {
      return name[0].toUpperCase();
    }
    return '?';
  }

  /// Displays a standardized [SnackBar] at the bottom of the screen.
  ///
  /// [isError]: If true, background color is red; otherwise green.
  static void showSnackBar(BuildContext context, String message,
      {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Shows a generic confirmation dialog with "Cancel" and "Confirm" buttons.
  ///
  /// Returns `true` if confirmed, `false` otherwise.
  static Future<bool> showConfirmationDialog(
    BuildContext context, {
    required String title,
    required String content,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(AppLocalizations.of(context)!.confirm),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// Returns the full country name for a given country code (e.g., "+1" -> "United States").
  static String getCountryName(String countryCode) {
    return AppConstants.countryCodes[countryCode] ?? 'Unknown Country';
  }

  /// Returns an emoji icon for a specific device type.
  static String getDeviceIcon(String deviceType) {
    return AppConstants.deviceIcons[deviceType] ?? '⚙️';
  }
}
