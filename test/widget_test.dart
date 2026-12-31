import 'package:demolition_empire/analytics/analytics_service.dart';
import 'package:demolition_empire/controllers/empire_controller.dart';
import 'package:demolition_empire/core/constants.dart';
import 'package:demolition_empire/game/buildings/building_generator.dart';
import 'package:demolition_empire/game/demolition_empire_game.dart';
import 'package:demolition_empire/models/achievement_model.dart';
import 'package:demolition_empire/models/career_model.dart';
import 'package:demolition_empire/models/machine_model.dart';
import 'package:demolition_empire/models/material_type.dart';
import 'package:demolition_empire/models/player_progress.dart';
import 'package:demolition_empire/models/world_model.dart';
import 'package:demolition_empire/monetisation/ad_service.dart';
import 'package:demolition_empire/monetisation/iap_service.dart';
import 'package:demolition_empire/repositories/mission_repository.dart';
import 'package:demolition_empire/repositories/progress_repository.dart';
import 'package:demolition_empire/services/audio_service.dart';
import 'package:demolition_empire/services/haptic_service.dart';
import 'package:demolition_empire/services/recycling_service.dart';
import 'package:demolition_empire/storage/local_storage.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MissionRepository', () {
    test('generates 108 deterministic missions across 6 worlds', () {
      final repo = MissionRepository();
      expect(WorldCatalog.worlds.length, 6);
      expect(repo.allMissions.length, 108);
      for (final w in WorldCatalog.worlds) {
        expect(repo.byWorld(w.id).length, 18);
        expect(w.chapterTitle, isNotEmpty);
        expect(w.clientOrg, isNotEmpty);
        expect(w.chapterStory, isNotEmpty);
      }
      for (final m in repo.allMissions) {
        expect(m.clientName, isNotEmpty);
        expect(m.targetWhat, isNotEmpty);
        expect(m.storyWhy, isNotEmpty);
        expect(m.methodHow, isNotEmpty);
        expect(m.tacticalSteps.length, 3);
        expect(['jcb', 'ball', 'breaker'], contains(m.recommendedTool));
        expect(m.foremanCallout, isNotEmpty);
        expect(m.debriefNote, isNotEmpty);
      }
      expect(repo.allMissions.first.floors, 3);
      expect(repo.allMissions.first.destructionTargetPct, greaterThanOrEqualTo(80));
      expect(repo.allMissions.first.seed, repo.allMissions.first.seed);
    });
  });

  group('PlayerProgress serialization', () {
    test('round-trips JSON cleanly', () {
      final p = PlayerProgress(cash: 4200, tokens: 55, recyclingFacilityLevel: 3, adTurboCharges: 2);
      p.unlockedMachines.add(MachineType.bulldozer.name);
      p.setUpgradeLevel(MachineType.excavator, UpgradeCategory.hydraulicPower, 4);
      p.addMaterialUnits(MaterialType.steel, 12);
      p.missionStars['suburb_1'] = 3;
      p.adUnlockedItems.add('nitro_breaker_tip');

      final restored = PlayerProgress.fromJson(p.toJson());
      expect(restored.cash, 4200);
      expect(restored.tokens, 55);
      expect(restored.recyclingFacilityLevel, 3);
      expect(restored.adTurboCharges, 2);
      expect(restored.adUnlockedItems.contains('nitro_breaker_tip'), isTrue);
      expect(restored.isMachineUnlocked(MachineType.bulldozer), isTrue);
      expect(restored.upgradeLevel(MachineType.excavator, UpgradeCategory.hydraulicPower), 4);
      expect(restored.materialUnits(MaterialType.steel), 12);
      expect(restored.totalStars, 3);
    });
  });

  group('RecyclingService', () {
    test('scales resale value with facility upgrades', () {
      const svc = RecyclingService();
      final inv = {MaterialType.steel: 10, MaterialType.concrete: 5};
      final lvl1 = svc.totalValue(inv, 1);
      final lvl3 = svc.totalValue(inv, 3);
      expect(lvl3, greaterThan(lvl1));
    });
  });

  group('EmpireController economy & persistence', () {
    test('handles upgrades, recycling sales, missions, and daily login', () async {
      final storage = LocalStorageService();
      await storage.init(useMemoryOnly: true);
      final progressRepo = ProgressRepository(storage);
      final missionRepo = MissionRepository();
      final ctrl = EmpireController(
        progressRepo: progressRepo,
        missionRepo: missionRepo,
        audio: AudioService(enabled: false),
        haptics: HapticService(enabled: false),
        analytics: AnalyticsService(),
        ads: AdService(),
        iap: IapService(),
      )..onInit();

      final startCash = ctrl.progress.cash;
      expect(startCash, GameConstants.startingCash);

      // Buy upgrade
      final upCost = UpgradeStatHelper.costForNextLevel(UpgradeCategory.enginePower, 0);
      expect(ctrl.buyUpgrade(MachineType.excavator, UpgradeCategory.enginePower), isTrue);
      expect(ctrl.progress.cash, startCash - upCost);
      expect(ctrl.progress.upgradeLevel(MachineType.excavator, UpgradeCategory.enginePower), 1);

      // Ad-exclusive rewards & turbo boost charge
      ctrl.grantAdTurboCharge();
      expect(ctrl.progress.adTurboCharges, 1);
      expect(ctrl.consumeAdTurboCharge(), isTrue);
      expect(ctrl.consumeAdTurboCharge(), isFalse);
      ctrl.grantAdExclusiveItem('gold_chrome_skin');
      expect(ctrl.progress.adUnlockedItems.contains('gold_chrome_skin'), isTrue);
      expect(ctrl.progress.unlockedSkins.contains('gold_chrome'), isTrue);

      // Complete mission
      final res = MissionResultData(
        mission: missionRepo.allMissions.first,
        destructionPct: 90,
        stars: 3,
        blocksDestroyed: 18,
        collectedMaterials: {MaterialType.brick: 8, MaterialType.steel: 3},
        protectedIntact: true,
        elapsedSeconds: 42,
      );
      final earned = ctrl.applyMissionResult(res);
      expect(earned, greaterThan(0));
      expect(ctrl.progress.unlockedAchievements.contains('first_swing'), isTrue);

      // Sell recycled materials
      final recycled = ctrl.sellAllRecycledMaterials();
      expect(recycled, greaterThan(0));
      expect(ctrl.progress.materialUnits(MaterialType.brick), 0);

      // Daily reward claims once per day
      expect(ctrl.claimDailyLoginReward(), isTrue);
      expect(ctrl.claimDailyLoginReward(), isFalse);

      // Confirm persisted to storage
      final reloaded = progressRepo.load();
      expect(reloaded.totalContractsCompleted, 1);
      expect(reloaded.cash, ctrl.progress.cash);
    });
  });

  group('ProceduralBuildingGenerator', () {
    test('produces deterministic layouts with static foundation', () {
      const gen = ProceduralBuildingGenerator();
      final mission = MissionRepository().allMissions.first;
      final a = gen.generate(world: Forge2DWorld(), mission: mission, onComponentDestroyed: (_) {});
      final b = gen.generate(world: Forge2DWorld(), mission: mission, onComponentDestroyed: (_) {});
      expect(a.components.length, b.components.length);
      expect(a.components.first.isStaticAnchor, isTrue);
      expect(a.totalDemolishable, greaterThan(8));
    });
  });

  group('AAA Career, Skins, Challenges & Backward Compat', () {
    test('CareerCatalog progresses across 7 stages and Lv.1-50 curve', () {
      expect(CareerCatalog.stages.length, 7);
      expect(CareerCatalog.stageForXp(0).level, 1);
      expect(CareerCatalog.stageForXp(1800).level, 5);
      expect(CareerCatalog.stageForXp(10725).level, 12);
      expect(CareerCatalog.stageForXp(200000).level, 50);
      expect(CareerCatalog.nextStageForXp(200000), isNull);
      expect(CareerCatalog.progressToNext(200000), 1.0);
      expect(CareerCatalog.playerLevelForXp(0), 1);
      expect(CareerCatalog.playerLevelForXp(1800), 5);
      expect(CareerCatalog.playerLevelForXp(10725), 12);
      expect(CareerCatalog.playerLevelForXp(29925), 20);
      expect(CareerCatalog.playerLevelForXp(91800), 35);
      expect(CareerCatalog.playerLevelForXp(187425), 50);
      expect(CareerCatalog.milestoneBlueprintsBetween(1, 5), 2);
      expect(CareerCatalog.milestoneBlueprintsBetween(4, 20), 8);
    });

    test('Recommended reward economy and Lv.1-50 machine unlocks match spec', () {
      final repo = MissionRepository();
      expect(repo.byWorld('suburb').first.contractValue, 500);
      expect(repo.byWorld('urban').first.contractValue, 1500);
      expect(repo.byWorld('industrial').first.contractValue, 4000);
      expect(repo.byWorld('mega').first.contractValue, 15000);
      expect(repo.byWorld('suburb').first.bonusReward, 250); // +50%

      const rec = RecyclingService();
      expect(rec.recyclingBonusPct(1), 10);
      expect(rec.recyclingBonusPct(3), 20);
      expect(rec.recyclingBonusPct(5), 30);

      final core = MachineCatalog.coreMilestones;
      expect(core.length, 6);
      expect(core[0].unlockLevel, 1);
      expect(core[0].unlockCost, 0);
      expect(core[1].unlockLevel, 5);
      expect(core[1].unlockCost, 5000);
      expect(core[2].unlockLevel, 12);
      expect(core[2].unlockCost, 18000);
      expect(core[3].unlockLevel, 20);
      expect(core[3].unlockCost, 45000);
      expect(core[4].unlockLevel, 35);
      expect(core[4].unlockCost, 120000);
      expect(core[5].unlockLevel, 50);
      expect(core[5].unlockCost, 300000);
    });

    test('PlayerProgress JSON supports new AAA fields and legacy saves missing them', () {
      final legacy = PlayerProgress.fromJson({'cash': 900, 'tokens': 12});
      expect(legacy.xp, 0);
      expect(legacy.blueprints, 0);
      expect(legacy.upgradeParts, 0);
      expect(legacy.bestCombo, 0);
      expect(legacy.highScore, 0);
      expect(legacy.selectedSkin, 'factory_amber');
      expect(legacy.unlockedSkins.contains('factory_amber'), isTrue);

      final modern = PlayerProgress(
        xp: 1250,
        blueprints: 4,
        upgradeParts: 17,
        bestCombo: 9,
        highScore: 6400,
        selectedSkin: 'crimson_works',
        lastIncomeClaimIso: '2026-12-30',
        unlockedSkins: {'factory_amber', 'crimson_works'},
        claimedDailyIds: {'daily_clear_2026-12-30'},
      );
      final restored = PlayerProgress.fromJson(modern.toJson());
      expect(restored.xp, 1250);
      expect(restored.blueprints, 4);
      expect(restored.upgradeParts, 17);
      expect(restored.bestCombo, 9);
      expect(restored.highScore, 6400);
      expect(restored.selectedSkin, 'crimson_works');
      expect(restored.lastIncomeClaimIso, '2026-12-30');
      expect(restored.unlockedSkins.contains('crimson_works'), isTrue);
      expect(restored.claimedDailyIds.contains('daily_clear_2026-12-30'), isTrue);
    });

    test('EmpireController applies +50%/+25%/+10% bonuses, blueprint milestones, and level-gating', () async {
      final storage = LocalStorageService();
      await storage.init(useMemoryOnly: true);
      final progressRepo = ProgressRepository(storage);
      final missionRepo = MissionRepository();
      final ctrl = EmpireController(
        progressRepo: progressRepo,
        missionRepo: missionRepo,
        audio: AudioService(enabled: false),
        haptics: HapticService(enabled: false),
        analytics: AnalyticsService(),
        ads: AdService(),
        iap: IapService(),
      )..onInit();

      expect(AchievementCatalog.all.length, 10);

      // Shake & target FPS persistence
      await ctrl.setShakeIntensity(0.45);
      await ctrl.setTargetFps(30);
      expect(progressRepo.shakeIntensity, closeTo(0.45, 0.001));
      expect(progressRepo.targetFps, 30);

      // Level-gating prevents buying Hydraulic Breaker before Lv.5 even with cash
      ctrl.progress.cash = 10000;
      expect(ctrl.buyMachine(MachineType.hydraulicBreaker), isFalse);

      // Incomplete attempt still gives meaningful progress
      final failRes = MissionResultData(
        mission: missionRepo.allMissions.first,
        destructionPct: 40,
        stars: 0,
        blocksDestroyed: 6,
        collectedMaterials: {},
        protectedIntact: true,
        elapsedSeconds: 20,
      );
      final failCash = ctrl.applyMissionResult(failRes, combo: 2, score: 650);
      expect(failCash, greaterThan(0));
      expect(ctrl.lastXpEarned, greaterThan(0));
      expect(ctrl.lastPartsEarned, 1);

      // 3-star house contract awards 500 base + 250 perfect (+50%) + 50 recycle (+10%) = 800
      final winRes = MissionResultData(
        mission: missionRepo.allMissions.first,
        destructionPct: 96,
        stars: 3,
        blocksDestroyed: 28,
        collectedMaterials: {MaterialType.concrete: 10},
        protectedIntact: true,
        elapsedSeconds: 45,
      );
      final earnedHouse = ctrl.applyMissionResult(winRes, combo: 6, score: 5400);
      expect(ctrl.lastBaseReward, 500);
      expect(ctrl.lastPerfectBonus, 250);
      expect(ctrl.lastRecyclingBonus, 50);
      expect(earnedHouse, 800);
      expect(ctrl.lastLeveledUp, isTrue);
      expect(ctrl.progress.unlockedAchievements.contains('chain_master'), isTrue);
      expect(ctrl.progress.unlockedAchievements.contains('score_legend'), isTrue);

      // Reach Lv.5 and verify Hydraulic Breaker unlocks for purchase at 5,000 coins
      ctrl.progress.xp = CareerCatalog.totalXpForLevel(5);
      ctrl.progress.cash = 6000;
      expect(ctrl.canBuyMachine(MachineType.hydraulicBreaker), isTrue);
      expect(ctrl.buyMachine(MachineType.hydraulicBreaker), isTrue);

      // Passive yard income claims once per day
      expect(ctrl.canClaimYardIncome, isTrue);
      final yardPaid = ctrl.claimYardIncome();
      expect(yardPaid, greaterThan(0));
      expect(ctrl.canClaimYardIncome, isFalse);

      // Daily challenge claim
      final ch = ctrl.dailyChallenges.first;
      expect(ch.isComplete, isTrue);
      expect(ctrl.claimDailyChallenge(ch), isTrue);
      expect(ctrl.claimDailyChallenge(ch), isFalse);

      // Buy & equip paint skin with tokens
      ctrl.progress.tokens = 50;
      expect(ctrl.buySkinWithTokens('crimson_works'), isTrue);
      expect(ctrl.progress.selectedSkin, 'crimson_works');
      expect(ctrl.progress.unlockedSkins.contains('crimson_works'), isTrue);
    });
  });
}
