import 'dart:io';

/// Google Mobile Ads OFFICIAL test unit IDs for safe development.
/// Replace with real AdMob unit IDs before production store release.
class AdConfig {
  AdConfig._();

  static const bool adsEnabled = false; // Temporarily disabled for preview testing
  static const int interstitialEveryNMissions = 2;

  static String get rewardedUnitId {
    if (Platform.isAndroid) return 'ca-app-pub-3940256099942544/5224354917';
    if (Platform.isIOS) return 'ca-app-pub-3940256099942544/1712485313';
    return '';
  }

  static String get interstitialUnitId {
    if (Platform.isAndroid) return 'ca-app-pub-3940256099942544/1033173712';
    if (Platform.isIOS) return 'ca-app-pub-3940256099942544/4411468910';
    return '';
  }
}
