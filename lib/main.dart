import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'analytics/analytics_service.dart';
import 'controllers/empire_controller.dart';
import 'core/logger.dart';
import 'core/theme.dart';
import 'monetisation/ad_service.dart';
import 'monetisation/iap_service.dart';
import 'repositories/mission_repository.dart';
import 'repositories/progress_repository.dart';
import 'screens/splash_screen.dart';
import 'services/audio_service.dart';
import 'services/haptic_service.dart';
import 'storage/local_storage.dart';

Future<void> _safeInit(String label, Future<void> Function() task) async {
  try {
    await task().timeout(const Duration(seconds: 4));
  } catch (e, st) {
    AppLogger.error('Startup', '$label init failed safely', e, st);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final analytics = AnalyticsService();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppLogger.error('FlutterError', details.exceptionAsString(), details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.error('PlatformError', error.toString(), error, stack);
    analytics.recordError(error, stack);
    return true;
  };

  // Enforce landscape gameplay orientation without blocking app launch on failure
  await _safeInit('Orientation', () async {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  });

  // Local offline-first Hive storage (falls back cleanly to memory on failure)
  final storage = LocalStorageService();
  await _safeInit('Storage', () => storage.init());

  final ads = AdService();
  final iap = IapService(
    onVerifiedPurchase: (sku) {
      if (Get.isRegistered<EmpireController>()) {
        Get.find<EmpireController>().grantVerifiedPurchase(sku);
      }
    },
  );

  Get.put(
    EmpireController(
      progressRepo: ProgressRepository(storage),
      missionRepo: MissionRepository(),
      audio: AudioService(),
      haptics: HapticService(),
      analytics: analytics,
      ads: ads,
      iap: iap,
    ),
    permanent: true,
  );

  // Render UI immediately so the app never stalls or ANRs on launch
  runApp(const DemolitionEmpireApp());

  // Initialize optional network/SDK services safely after the first frame
  unawaited(_safeInit('Analytics', () => analytics.init()));
  unawaited(_safeInit('Ads', () => ads.init()));
  unawaited(_safeInit('IAP', () => iap.init()));
}

class DemolitionEmpireApp extends StatelessWidget {
  const DemolitionEmpireApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Demolition Empire',
      debugShowCheckedModeBanner: false,
      theme: buildEmpireTheme(),
      home: const SplashScreen(),
    );
  }
}
