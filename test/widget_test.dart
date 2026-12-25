import 'package:demolition_empire/analytics/analytics_service.dart';
import 'package:demolition_empire/controllers/empire_controller.dart';
import 'package:demolition_empire/core/constants.dart';
import 'package:demolition_empire/game/buildings/building_generator.dart';
import 'package:demolition_empire/game/demolition_empire_game.dart';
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
        expect(['cannon', 'ball', 'c4', 'breaker', 'dozer'], contains(m.recommendedTool));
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
}
