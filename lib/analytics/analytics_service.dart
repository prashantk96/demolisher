import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import '../core/logger.dart';

/// Wraps Firebase Analytics and Crashlytics gracefully so offline builds
/// without google-services.json / GoogleService-Info.plist run cleanly.
class AnalyticsService {
  bool _ready = false;
  bool get isReady => _ready;

  Future<void> init() async {
    try {
      await Firebase.initializeApp();
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
      _ready = true;
      AppLogger.info('Analytics', 'Firebase initialized.');
    } catch (e) {
      _ready = false;
      AppLogger.info(
        'Analytics',
        'Firebase config not present; analytics & Crashlytics running as no-op.',
      );
    }
  }

  Future<void> logEvent(String name, [Map<String, Object>? parameters]) async {
    if (!_ready) return;
    try {
      await FirebaseAnalytics.instance.logEvent(name: name, parameters: parameters);
    } catch (e) {
      AppLogger.warn('Analytics', 'Event "$name" skipped: $e');
    }
  }

  Future<void> recordError(Object error, StackTrace stack, {String? reason}) async {
    if (!_ready) return;
    try {
      await FirebaseCrashlytics.instance.recordError(error, stack, reason: reason);
    } catch (_) {}
  }
}
