import 'package:get/get.dart';
import '../analytics/analytics_service.dart';
import '../configuration/iap_config.dart';
import '../core/constants.dart';
import '../game/demolition_empire_game.dart';
import '../models/achievement_model.dart';
import '../models/machine_model.dart';
import '../models/material_type.dart';
import '../models/mission_model.dart';
import '../models/player_progress.dart';
import '../monetisation/ad_service.dart';
import '../monetisation/iap_service.dart';
import '../repositories/mission_repository.dart';
import '../repositories/progress_repository.dart';
import '../services/audio_service.dart';
import '../services/haptic_service.dart';
import '../services/recycling_service.dart';

/// Application-level GetX controller managing progression, economy, garage,
/// recycling, missions, and settings. Completely separate from Flame's loop.
class EmpireController extends GetxController {
  EmpireController({
    required this.progressRepo,
    required this.missionRepo,
    required this.audio,
    required this.haptics,
    required this.analytics,
    required this.ads,
    required this.iap,
    this.recycling = const RecyclingService(),
  });

  final ProgressRepository progressRepo;
  final MissionRepository missionRepo;
  final AudioService audio;
  final HapticService haptics;
  final AnalyticsService analytics;
  final AdService ads;
  final IapService iap;
  final RecyclingService recycling;

  late final Rx<PlayerProgress> _progressRx;
  PlayerProgress get progress => _progressRx.value;

  final RxBool soundEnabled = true.obs;
  final RxBool hapticsEnabled = true.obs;
  final RxDouble controlSensitivity = 1.0.obs;
  final Rx<GraphicsQuality> graphicsQuality = GraphicsQuality.high.obs;

  @override
  void onInit() {
    super.onInit();
    _progressRx = progressRepo.load().obs;
    soundEnabled.value = progressRepo.soundEnabled;
    hapticsEnabled.value = progressRepo.hapticsEnabled;
    controlSensitivity.value = progressRepo.controlSensitivity;
    graphicsQuality.value = GraphicsQuality.values.firstWhere(
      (q) => q.name == progressRepo.graphicsPreset,
      orElse: () => GraphicsQuality.high,
    );
    audio.enabled = soundEnabled.value;
    haptics.enabled = hapticsEnabled.value;
  }

  void _commit() {
    _progressRx.refresh();
    progressRepo.save(progress);
  }

  Future<void> toggleSound(bool v) async {
    soundEnabled.value = v;
    audio.enabled = v;
    await progressRepo.setSoundEnabled(v);
  }

  Future<void> toggleHaptics(bool v) async {
    hapticsEnabled.value = v;
    haptics.enabled = v;
    await progressRepo.setHapticsEnabled(v);
  }

  Future<void> setSensitivity(double v) async {
    final clamped = v.clamp(0.5, 1.8);
    controlSensitivity.value = clamped;
    await progressRepo.setControlSensitivity(clamped);
  }

  Future<void> setGraphicsQuality(GraphicsQuality q) async {
    graphicsQuality.value = q;
    await progressRepo.setGraphicsPreset(q.name);
  }

  bool buyMachine(MachineType type) {
    if (progress.isMachineUnlocked(type)) return false;
    final spec = MachineCatalog.byType(type);
    if (progress.cash < spec.unlockCost) return false;
    progress.cash -= spec.unlockCost;
    progress.unlockedMachines.add(type.name);
    progress.selectedMachine = type;
    _checkAchievements();
    _commit();
    analytics.logEvent('machine_purchased', {'machine': type.name});
    return true;
  }

  void selectMachine(MachineType type) {
    if (!progress.isMachineUnlocked(type)) return;
    progress.selectedMachine = type;
    _commit();
  }

  void selectAttachment(ExcavatorAttachment att) {
    progress.selectedAttachment = att;
    _commit();
  }

  bool buyUpgrade(MachineType machine, UpgradeCategory cat) {
    final cur = progress.upgradeLevel(machine, cat);
    if (cur >= UpgradeStatHelper.maxLevel) return false;
    final cost = UpgradeStatHelper.costForNextLevel(cat, cur);
    if (progress.cash < cost) return false;
    progress.cash -= cost;
    progress.setUpgradeLevel(machine, cat, cur + 1);
    _commit();
    analytics.logEvent('upgrade_purchased', {
      'machine': machine.name,
      'category': cat.name,
      'level': cur + 1,
    });
    return true;
  }

  int applyMissionResult(MissionResultData result, {bool doubleReward = false}) {
    final mission = result.mission;
    if (mission.type == MissionType.sandbox) {
      progress.totalBlocksDestroyed += result.blocksDestroyed;
      _commit();
      return 0;
    }

    var earned = 0;
    if (result.stars > 0) {
      final starBonus = (result.stars == 3) ? mission.bonusReward : (result.stars == 2 ? (mission.bonusReward ~/ 2) : 0);
      earned = mission.contractValue + starBonus;
      if (doubleReward) earned *= 2;
      progress.cash += earned;
      progress.totalContractsCompleted++;
      final prevStars = progress.missionStars[mission.id] ?? 0;
      if (result.stars > prevStars) {
        progress.missionStars[mission.id] = result.stars;
      }
    }

    result.collectedMaterials.forEach((mat, qty) {
      progress.addMaterialUnits(mat, qty);
    });
    progress.totalBlocksDestroyed += result.blocksDestroyed;
    if (result.destructionPct > progress.bestCollapseScore) {
      progress.bestCollapseScore = result.destructionPct;
    }
    _checkAchievements();
    _commit();
    analytics.logEvent('mission_finished', {
      'mission_id': mission.id,
      'stars': result.stars,
      'pct': result.destructionPct,
    });
    return earned;
  }

  int sellAllRecycledMaterials() {
    final inv = <MaterialType, int>{};
    for (final t in MaterialType.values) {
      final q = progress.materialUnits(t);
      if (q > 0) inv[t] = q;
    }
    final earned = recycling.totalValue(inv, progress.recyclingFacilityLevel);
    if (earned <= 0) return 0;
    progress.recycledInventory.clear();
    progress.cash += earned;
    _commit();
    analytics.logEvent('materials_recycled', {'cash': earned});
    return earned;
  }

  bool upgradeRecyclingFacility() {
    if (progress.recyclingFacilityLevel >= RecyclingService.maxFacilityLevel) return false;
    final cost = recycling.upgradeCost(progress.recyclingFacilityLevel);
    if (progress.cash < cost) return false;
    progress.cash -= cost;
    progress.recyclingFacilityLevel++;
    _checkAchievements();
    _commit();
    return true;
  }

  bool claimDailyLoginReward() {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (progress.lastLoginIso == today) return false;
    progress.lastLoginIso = today;
    progress.loginStreak = (progress.loginStreak % 7) + 1;
    progress.cash += GameConstants.dailyLoginBaseCash + progress.loginStreak * 75;
    progress.tokens += 3;
    _commit();
    return true;
  }

  void grantVerifiedPurchase(String productId) {
    if (productId == IapConfig.removeAdsId) {
      progress.adsRemoved = true;
    } else if (productId == IapConfig.starterPackId) {
      progress.cash += 2500;
      progress.tokens += 40;
    } else if (productId == IapConfig.skinsPackId) {
      progress.unlockedSkins.addAll(['stealth_black', 'brushed_titanium']);
    }
    _commit();
  }

  void grantBonusCash(int amount) {
    progress.cash += amount;
    _commit();
  }

  void grantAdTurboCharge() {
    progress.adTurboCharges++;
    _commit();
    analytics.logEvent('ad_turbo_granted', {'charges': progress.adTurboCharges});
  }

  bool consumeAdTurboCharge() {
    if (progress.adTurboCharges <= 0) return false;
    progress.adTurboCharges--;
    _commit();
    return true;
  }

  void grantAdExclusiveItem(String itemId) {
    if (itemId == 'gold_chrome_skin') {
      progress.unlockedSkins.add('gold_chrome');
    }
    progress.adUnlockedItems.add(itemId);
    _commit();
    analytics.logEvent('ad_exclusive_unlocked', {'item': itemId});
  }

  void _checkAchievements() {
    void unlock(String id) {
      if (progress.unlockedAchievements.contains(id)) return;
      final def = AchievementCatalog.all.firstWhere((a) => a.id == id);
      progress.unlockedAchievements.add(id);
      progress.cash += def.rewardCash;
      progress.tokens += def.rewardTokens;
    }

    if (progress.totalContractsCompleted >= 1) unlock('first_swing');
    if (progress.totalBlocksDestroyed >= 50) unlock('wrecking_crew');
    if (progress.unlockedMachines.length >= 3) unlock('heavy_iron');
    if (progress.recyclingFacilityLevel >= 2) unlock('green_demo');
    if (progress.totalContractsCompleted >= 25) unlock('empire_builder');
  }
}
