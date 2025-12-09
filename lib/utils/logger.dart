// utils/logger.dart
import 'dart:developer' as developer;

import 'package:smarthomeautomation/config/app_config.dart';

/// Centralized logging utility for the application.
///
/// Wraps [dart:developer.log] to provide consistent logging for:
/// - Info, Debug, Warning, and Error messages
/// - API calls and params
/// - User interactions
///
/// Debug logs are only printed when [AppConfig.isDebug] is true.
class AppLogger {
  /// Logs an informational message.
  static void info(String message, {String? tag}) {
    developer.log('ℹ️ INFO: $message', name: tag ?? 'AppLogger');
  }

  /// Logs a debug message (only visible in debug mode).
  static void debug(String message, {String? tag}) {
    if (AppConfig.isDebug) {
      developer.log('🐛 DEBUG: $message', name: tag ?? 'AppLogger');
    }
  }

  /// Logs a warning message.
  static void warning(String message, {String? tag}) {
    developer.log('⚠️ WARNING: $message', name: tag ?? 'AppLogger');
  }

  /// Logs an error message with optional stack trace.
  static void error(String message,
      {dynamic error, StackTrace? stackTrace, String? tag}) {
    developer.log(
      '❌ ERROR: $message\nError: $error\nStack: $stackTrace',
      name: tag ?? 'AppLogger',
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Logs details about an API call (Debug only).
  static void apiCall(String endpoint,
      {Map<String, dynamic>? params, String? tag}) {
    if (AppConfig.isDebug) {
      developer.log(
        '🌐 API CALL: $endpoint\nParams: $params',
        name: tag ?? 'AppLogger',
      );
    }
  }

  /// Logs a user interaction event (Debug only).
  static void userAction(String action,
      {Map<String, dynamic>? details, String? tag}) {
    if (AppConfig.isDebug) {
      developer.log(
        '👤 USER ACTION: $action\nDetails: $details',
        name: tag ?? 'AppLogger',
      );
    }
  }
}
