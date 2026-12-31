import 'package:get/get.dart';
import '../analytics/analytics_service.dart';
import '../configuration/iap_config.dart';
import '../core/constants.dart';
import '../game/demolition_empire_game.dart';
import '../models/achievement_model.dart';
import '../models/career_model.dart';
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
  final RxDouble shakeIntensity = 1.0.obs;
  final RxInt targetFps = 60.obs;
  final Rx<GraphicsQuality> graphicsQuality = GraphicsQuality.high.obs;

  // Last completed mission reward breakdown (for celebratory results UI)
  int lastBaseReward = 0;
  int lastPerfectBonus = 0;
  int lastPrecisionBonus = 0;
  int lastRecyclingBonus = 0;
  int lastRecyclingBonusPct = 10;
  int lastXpEarned = 0;
  int lastBlueprintsEarned = 0;
  int lastPartsEarned = 0;
  int lastNewLevel = 1;
  bool lastLeveledUp = false;
  bool lastRankedUp = false;
  List<String> lastUnlockedMachineNames = const [];

  int get playerLevel => CareerCatalog.playerLevelForXp(progress.xp);
  double get levelProgress => CareerCatalog.levelProgressForXp(progress.xp);
  int get nextLevelXp => CareerCatalog.totalXpForLevel(playerLevel + 1);
  int get recyclingBonusPct => recycling.recyclingBonusPct(progress.recyclingFacilityLevel);
  CareerStage get careerStage => CareerCatalog.stageForXp(progress.xp);
  CareerStage? get nextCareerStage => CareerCatalog.nextStageForXp(progress.xp);
  double get careerProgress => CareerCatalog.progressToNext(progress.xp);

  /// Next locked milestone machine the player is working toward (by level).
  MachineSpec? get nextMilestoneMachine {
    final curLvl = playerLevel;
    for (final m in MachineCatalog.coreMilestones) {
      if (!progress.isMachineUnlocked(m.type) || curLvl < m.unlockLevel) {
        return m;
      }
    }
    return null;
  }

  @override
  void onInit() {
    super.onInit();
    _progressRx = progressRepo.load().obs;
    soundEnabled.value = progressRepo.soundEnabled;
    hapticsEnabled.value = progressRepo.hapticsEnabled;
    controlSensitivity.value = progressRepo.controlSensitivity;
    shakeIntensity.value = progressRepo.shakeIntensity;
    targetFps.value = progressRepo.targetFps == 30 ? 30 : 60;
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

  Future<void> setShakeIntensity(double v) async {
    final clamped = v.clamp(0.0, 1.5);
    shakeIntensity.value = clamped;
    await progressRepo.setShakeIntensity(clamped);
  }

  Future<void> setTargetFps(int fps) async {
    final clean = fps == 30 ? 30 : 60;
    targetFps.value = clean;
    await progressRepo.setTargetFps(clean);
  }

  Future<void> setGraphicsQuality(GraphicsQuality q) async {
    graphicsQuality.value = q;
    await progressRepo.setGraphicsPreset(q.name);
  }

  bool canBuyMachine(MachineType type) {
    if (progress.isMachineUnlocked(type)) return false;
    final spec = MachineCatalog.byType(type);
    return playerLevel >= spec.unlockLevel && progress.cash >= spec.unlockCost;
  }

  bool buyMachine(MachineType type) {
    if (progress.isMachineUnlocked(type)) return false;
    final spec = MachineCatalog.byType(type);
    if (playerLevel < spec.unlockLevel) return false;
    if (progress.cash < spec.unlockCost) return false;
    progress.cash -= spec.unlockCost;
    progress.unlockedMachines.add(type.name);
    progress.selectedMachine = type;
    _checkAchievements();
    _commit();
    analytics.logEvent('machine_purchased', {'machine': type.name, 'cost': spec.unlockCost});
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

  int applyMissionResult(
    MissionResultData result, {
    bool doubleReward = false,
    int combo = 0,
    int score = 0,
  }) {
    final mission = result.mission;
    lastBaseReward = 0;
    lastPerfectBonus = 0;
    lastPrecisionBonus = 0;
    lastRecyclingBonus = 0;
    lastRecyclingBonusPct = recyclingBonusPct;
    lastXpEarned = 0;
    lastBlueprintsEarned = 0;
    lastPartsEarned = 0;
    lastNewLevel = playerLevel;
    lastLeveledUp = false;
    lastRankedUp = false;
    lastUnlockedMachineNames = const [];

    if (mission.type == MissionType.sandbox) {
      progress.totalBlocksDestroyed += result.blocksDestroyed;
      if (combo > progress.bestCombo) progress.bestCombo = combo;
      if (score > progress.highScore) progress.highScore = score;
      _commit();
      return 0;
    }

    final prevLevel = playerLevel;
    final prevStage = careerStage.level;
    var earned = 0;
    if (result.stars > 0) {
      lastBaseReward = mission.contractValue;
      // Perfect demolition: +50% bonus (3★)
      if (result.stars == 3) {
        lastPerfectBonus = (lastBaseReward * 0.50).round();
      }
      // Precision challenge: +25% bonus
      final isPrecision = mission.type == MissionType.precisionDemolition ||
          (mission.type == MissionType.protectNeighbor && result.protectedIntact) ||
          mission.type == MissionType.selectiveWall;
      if (isPrecision && result.protectedIntact) {
        lastPrecisionBonus = (lastBaseReward * 0.25).round();
      }
      // Material recycling bonus: +10% (Lv.1) .. +30% (Lv.5)
      if (result.collectedMaterials.isNotEmpty) {
        lastRecyclingBonus = (lastBaseReward * lastRecyclingBonusPct / 100.0).round();
      }
      final rankBoost = 1.0 + careerStage.incomeBonusPct / 100.0;
      earned = ((lastBaseReward + lastPerfectBonus + lastPrecisionBonus + lastRecyclingBonus) * rankBoost).round();
      if (doubleReward) earned *= 2;
      progress.cash += earned;
      progress.totalContractsCompleted++;
      final prevStars = progress.missionStars[mission.id] ?? 0;
      if (result.stars > prevStars) {
        progress.missionStars[mission.id] = result.stars;
      }
      final tierXpScale = switch (mission.worldId) {
        'suburb' => 1.0,
        'urban' => 1.45,
        'industrial' || 'mountain' => 2.1,
        'mega' || 'disaster' => 3.4,
        _ => 1.0,
      };
      lastXpEarned = ((280 + result.stars * 120 + mission.difficulty * 45) * tierXpScale).round() +
          (combo >= 3 ? combo * 22 : 0);
      lastPartsEarned = 2 + result.stars * 2;
    } else {
      // Meaningful progress even on incomplete attempts!
      lastXpEarned = 60 + result.destructionPct;
      lastPartsEarned = 1;
      earned = (mission.contractValue * 0.12 * (result.destructionPct / 100.0)).round().clamp(40, 2500);
      lastBaseReward = earned;
      progress.cash += earned;
    }

    progress.xp += lastXpEarned;
    final newLevel = playerLevel;
    lastNewLevel = newLevel;
    lastLeveledUp = newLevel > prevLevel;
    lastRankedUp = careerStage.level > prevStage;

    // Career milestones award Machine Blueprints!
    final milestoneBps = CareerCatalog.milestoneBlueprintsBetween(prevLevel, newLevel);
    final stageBp = lastRankedUp ? 1 : 0;
    final starBp = result.stars >= 3 ? 1 : 0;
    lastBlueprintsEarned = milestoneBps + stageBp + starBp;

    if (lastLeveledUp) {
      lastUnlockedMachineNames = MachineCatalog.all
          .where((m) => m.unlockLevel > prevLevel && m.unlockLevel <= newLevel)
          .map((m) => m.shortName)
          .toList(growable: false);
    }

    progress.blueprints += lastBlueprintsEarned;
    progress.upgradeParts += lastPartsEarned;

    result.collectedMaterials.forEach((mat, qty) {
      progress.addMaterialUnits(mat, qty);
    });
    progress.totalBlocksDestroyed += result.blocksDestroyed;
    if (result.destructionPct > progress.bestCollapseScore) {
      progress.bestCollapseScore = result.destructionPct;
    }
    if (combo > progress.bestCombo) progress.bestCombo = combo;
    if (score > progress.highScore) progress.highScore = score;
    _checkAchievements();
    _commit();
    analytics.logEvent('mission_finished', {
      'mission_id': mission.id,
      'stars': result.stars,
      'pct': result.destructionPct,
      'score': score,
      'xp': lastXpEarned,
      'level': newLevel,
    });
    return earned;
  }

  void selectSkin(String skinId) {
    if (!progress.unlockedSkins.contains(skinId)) return;
    progress.selectedSkin = skinId;
    _commit();
  }

  bool buySkinWithTokens(String skinId) {
    if (progress.unlockedSkins.contains(skinId)) {
      selectSkin(skinId);
      return true;
    }
    final skin = MachineSkinCatalog.byId(skinId);
    if (progress.tokens < skin.tokenCost) return false;
    progress.tokens -= skin.tokenCost;
    progress.unlockedSkins.add(skinId);
    progress.selectedSkin = skinId;
    _commit();
    return true;
  }

  int get dailyYardIncome {
    final base = 120 + progress.totalContractsCompleted * 35 + progress.unlockedMachines.length * 45;
    return (base * (1.0 + careerStage.incomeBonusPct / 100.0)).round();
  }

  bool get canClaimYardIncome {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return progress.totalContractsCompleted > 0 && progress.lastIncomeClaimIso != today;
  }

  int claimYardIncome() {
    if (!canClaimYardIncome) return 0;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final payout = dailyYardIncome;
    progress.lastIncomeClaimIso = today;
    progress.cash += payout;
    _commit();
    return payout;
  }

  List<DailyChallengeDef> get dailyChallenges {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return [
      DailyChallengeDef(
        id: 'daily_clear_$today',
        title: 'Site Sweeper',
        description: 'Complete 1 demolition contract today (progress carries safely).',
        rewardCash: 350,
        rewardTokens: 4,
        rewardXp: 150,
        target: 1,
        current: progress.totalContractsCompleted.clamp(0, 1),
      ),
      DailyChallengeDef(
        id: 'daily_blocks_$today',
        title: 'Structural Wreckage',
        description: 'Break 25 structural blocks across any mode.',
        rewardCash: 450,
        rewardTokens: 6,
        rewardXp: 200,
        target: 25,
        current: progress.totalBlocksDestroyed.clamp(0, 25),
      ),
      DailyChallengeDef(
        id: 'daily_combo_$today',
        title: 'Chain Specialist',
        description: 'Achieve a destruction chain combo of ×4 or higher.',
        rewardCash: 550,
        rewardTokens: 8,
        rewardXp: 250,
        target: 4,
        current: progress.bestCombo.clamp(0, 4),
      ),
    ];
  }

  bool claimDailyChallenge(DailyChallengeDef ch) {
    if (!ch.isComplete || progress.claimedDailyIds.contains(ch.id)) return false;
    progress.claimedDailyIds.add(ch.id);
    progress.cash += ch.rewardCash;
    progress.tokens += ch.rewardTokens;
    progress.xp += ch.rewardXp;
    _commit();
    return true;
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
    progress.xp += 80;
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
      progress.xp += 120;
    }

    if (progress.totalContractsCompleted >= 1) unlock('first_swing');
    if (progress.totalBlocksDestroyed >= 50) unlock('wrecking_crew');
    if (progress.unlockedMachines.length >= 3) unlock('heavy_iron');
    if (progress.recyclingFacilityLevel >= 2) unlock('green_demo');
    if (progress.totalContractsCompleted >= 25) unlock('empire_builder');
    if (progress.bestCombo >= 5) unlock('chain_master');
    if (progress.totalBlocksDestroyed >= 250) unlock('demolition_pro');
    if (progress.totalStars >= 15) unlock('star_collector');
    if (progress.unlockedMachines.length >= 6) unlock('full_fleet');
    if (progress.highScore >= 5000) unlock('score_legend');
  }
}
