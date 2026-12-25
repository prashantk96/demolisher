import 'package:flutter/foundation.dart';

class AppLogger {
  AppLogger._();

  static void info(String tag, String message) {
    if (kDebugMode) {
      debugPrint('[$tag] $message');
    }
  }

  static void warn(String tag, String message) {
    if (kDebugMode) {
      debugPrint('[$tag][WARN] $message');
    }
  }

  static void error(String tag, String message, [Object? err, StackTrace? st]) {
    if (kDebugMode) {
      debugPrint('[$tag][ERROR] $message ${err ?? ''}');
      if (st != null) debugPrint('$st');
    }
  }
}
