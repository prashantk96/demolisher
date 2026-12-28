import 'dart:io';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../configuration/ad_config.dart';
import '../core/logger.dart';

/// Ethical, frequency-capped Google Mobile Ads wrapper using official test IDs.
class AdService {
  bool _sdkReady = false;
  RewardedAd? _rewardedAd;
  InterstitialAd? _interstitialAd;
  int _missionsSinceInterstitial = 0;

  bool get isAvailable => _sdkReady && (Platform.isAndroid || Platform.isIOS);

  Future<void> init() async {
    if (!AdConfig.adsEnabled) return;
    if (!Platform.isAndroid && !Platform.isIOS) return;
    try {
      await MobileAds.instance.initialize();
      _sdkReady = true;
      loadRewarded();
      loadInterstitial();
    } catch (e) {
      AppLogger.warn('Ads', 'AdMob init skipped (offline/unavailable): $e');
    }
  }

  void loadRewarded() {
    if (!AdConfig.adsEnabled || !isAvailable || AdConfig.rewardedUnitId.isEmpty) return;
    RewardedAd.load(
      adUnitId: AdConfig.rewardedUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewardedAd = ad,
        onAdFailedToLoad: (err) {
          _rewardedAd = null;
          AppLogger.info('Ads', 'Rewarded load failed: ${err.message}');
        },
      ),
    );
  }

  void loadInterstitial() {
    if (!AdConfig.adsEnabled || !isAvailable || AdConfig.interstitialUnitId.isEmpty) return;
    InterstitialAd.load(
      adUnitId: AdConfig.interstitialUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (err) {
          _interstitialAd = null;
          AppLogger.info('Ads', 'Interstitial load failed: ${err.message}');
        },
      ),
    );
  }

  /// Shows an optional rewarded ad; invokes [onRewardEarned] only on completion.
  /// When [AdConfig.adsEnabled] is false, grants the reward immediately for preview.
  Future<bool> showRewarded({required void Function() onRewardEarned}) async {
    if (!AdConfig.adsEnabled) {
      onRewardEarned();
      return true;
    }
    final ad = _rewardedAd;
    if (ad == null) {
      loadRewarded();
      return false;
    }
    _rewardedAd = null;
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        loadRewarded();
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        loadRewarded();
      },
    );
    await ad.show(onUserEarnedReward: (_, _) {
      earned = true;
      onRewardEarned();
    });
    return earned;
  }

  /// Shows a frequency-capped interstitial ONLY between completed missions.
  Future<void> maybeShowMissionInterstitial({required bool adsRemoved}) async {
    if (!AdConfig.adsEnabled || adsRemoved) return;
    _missionsSinceInterstitial++;
    if (_missionsSinceInterstitial < AdConfig.interstitialEveryNMissions) return;
    final ad = _interstitialAd;
    if (ad == null) {
      loadInterstitial();
      return;
    }
    _missionsSinceInterstitial = 0;
    _interstitialAd = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        loadInterstitial();
      },
    );
    await ad.show();
  }
}
