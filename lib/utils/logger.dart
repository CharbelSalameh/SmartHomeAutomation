// utils/logger.dart
import 'dart:developer' as developer;

import 'package:smarthomeautomation/config/app_config.dart';

class AppLogger {
  static void info(String message, {String? tag}) {
    developer.log('ℹ️ INFO: $message', name: tag ?? 'AppLogger');
  }

  static void debug(String message, {String? tag}) {
    if (AppConfig.isDebug) {
      developer.log('🐛 DEBUG: $message', name: tag ?? 'AppLogger');
    }
  }

  static void warning(String message, {String? tag}) {
    developer.log('⚠️ WARNING: $message', name: tag ?? 'AppLogger');
  }

  static void error(String message,
      {dynamic error, StackTrace? stackTrace, String? tag}) {
    developer.log(
      '❌ ERROR: $message\nError: $error\nStack: $stackTrace',
      name: tag ?? 'AppLogger',
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void apiCall(String endpoint,
      {Map<String, dynamic>? params, String? tag}) {
    if (AppConfig.isDebug) {
      developer.log(
        '🌐 API CALL: $endpoint\nParams: $params',
        name: tag ?? 'AppLogger',
      );
    }
  }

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
