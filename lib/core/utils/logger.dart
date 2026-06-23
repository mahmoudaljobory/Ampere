import 'dart:developer' as dev;

import 'package:flutter/foundation.dart';

/// Lightweight debug-only logger. Calls are no-ops in release builds.
abstract final class AppLogger {
  static void warning(String tag, String message, [Object? error]) {
    if (kDebugMode) {
      dev.log('⚠ $message', name: tag, error: error);
    }
  }

  static void error(String tag, String message, Object error,
      [StackTrace? stack]) {
    if (kDebugMode) {
      dev.log('✖ $message', name: tag, error: error, stackTrace: stack);
    }
  }
}
