import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'analytics/analytics_service.dart';
import 'controllers/empire_controller.dart';
import 'core/theme.dart';
import 'monetisation/ad_service.dart';
import 'monetisation/iap_service.dart';
import 'repositories/mission_repository.dart';
import 'repositories/progress_repository.dart';
import 'screens/splash_screen.dart';
import 'services/audio_service.dart';
import 'services/haptic_service.dart';
import 'storage/local_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Enforce landscape gameplay orientation across Android & iOS
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  final storage = LocalStorageService();
  await storage.init();

  final analytics = AnalyticsService();
  await analytics.init();

  final ads = AdService();
  await ads.init();

  late final EmpireController empireController;
  final iap = IapService(
    onVerifiedPurchase: (sku) => empireController.grantVerifiedPurchase(sku),
  );
  await iap.init();

  empireController = Get.put(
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

  runApp(const DemolitionEmpireApp());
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
