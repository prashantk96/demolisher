import 'dart:math' as math;
import 'package:flame_forge2d/flame_forge2d.dart';
import '../../core/constants.dart';
import '../../models/machine_model.dart';
import '../../models/material_type.dart';
import '../../models/mission_model.dart';
import '../../models/player_progress.dart';
import '../../models/world_model.dart';
import '../../services/audio_service.dart';
import '../../services/haptic_service.dart';
import 'buildings/building_generator.dart';
import 'buildings/structural_component.dart';
import 'destruction/debris_pool.dart';
import 'environments/industrial_backdrop.dart';
import 'machinery/excavator_machine.dart';
import 'machinery/heavy_machine_base.dart';
import 'machinery/machine_controls.dart';
import 'machinery/other_machines.dart';
import 'particles/particle_system.dart';
import 'physics/ground_component.dart';

/// Read-only snapshot polled infrequently (~6 Hz) by Flutter HUD overlay.
class HudSnapshot {
  const HudSnapshot({
    required this.destructionPct,
    required this.fuelPct,
    required this.remainingSeconds,
    required this.blocksRemaining,
    required this.totalBlocks,
    required this.debrisCount,
    required this.collectedCount,
    required this.machineName,
    required this.attachment,
    required this.protectedIntact,
    required this.slowMoActive,
  });

  final int destructionPct;
  final int fuelPct;
  final int? remainingSeconds;
  final int blocksRemaining;
  final int totalBlocks;
  final int debrisCount;
  final int collectedCount;
  final String machineName;
  final ExcavatorAttachment attachment;
  final bool protectedIntact;
  final bool slowMoActive;
}

class MissionResultData {
  const MissionResultData({
    required this.mission,
    required this.destructionPct,
    required this.stars,
    required this.blocksDestroyed,
    required this.collectedMaterials,
    required this.protectedIntact,
    required this.elapsedSeconds,
  });

  final MissionDefinition mission;
  final int destructionPct;
  final int stars;
  final int blocksDestroyed;
  final Map<MaterialType, int> collectedMaterials;
  final bool protectedIntact;
  final double elapsedSeconds;
}

/// Core playable Forge2D demolition game loop.
/// Keeps all physics outside GetX/Widget rebuilds for silky-smooth performance.
class DemolitionEmpireGame extends Forge2DGame {
  DemolitionEmpireGame({
    required this.mission,
    required this.progress,
    required this.audio,
    required this.haptics,
    required this.quality,
    required this.onMissionComplete,
    this.onHudTick,
    double controlSensitivity = 1.0,
  }) : controlInput = MachineControlInput()..sensitivity = controlSensitivity,
       worldDef = WorldCatalog.byId(mission.worldId),
       super(
         gravity: Vector2(0, GameConstants.gravityY),
         metersToPixels: GameConstants.metersToPixels,
       );

  final MissionDefinition mission;
  final PlayerProgress progress;
  final AudioService audio;
  final HapticService haptics;
  final GraphicsQuality quality;
  final void Function(MissionResultData result) onMissionComplete;
  final void Function(HudSnapshot snapshot)? onHudTick;
  final WorldDefinition worldDef;
  final MachineControlInput controlInput;

  late final DebrisManager debrisManager;
  late final DemolitionParticleSystem particleSystem;
  HeavyMachineBase? activeMachine;
  final List<StructuralComponent> _structure = [];
  final Map<MaterialType, int> _collectedMaterials = {};

  int _totalDemolishable = 0;
  int _destroyedCount = 0;
  bool _protectedIntact = true;
  bool _missionFinished = false;
  bool _cameraFollowMachine = true;
  bool _slowMo = false;
  bool _debugJoints = false;
  double _elapsed = 0;
  double _hudTimer = 0;
  double _shakeMag = 0;
  double _targetZoom = 1.0;
  double _currentZoom = 1.0;
  double _autoSlowMo = 0;
  final math.Random _rng = math.Random();
  final _generator = const ProceduralBuildingGenerator();
  final _machineSpawn = Vector2(1.2, GameConstants.groundY - 1.1);

  int get maxDebris => switch (quality) {
    GraphicsQuality.low => GameConstants.maxActiveDebrisLow,
    GraphicsQuality.medium => GameConstants.maxActiveDebrisMedium,
    GraphicsQuality.high => GameConstants.maxActiveDebrisHigh,
  };

  int get maxParticles => switch (quality) {
    GraphicsQuality.low => GameConstants.maxParticlesLow,
    GraphicsQuality.medium => GameConstants.maxParticlesMedium,
    GraphicsQuality.high => GameConstants.maxParticlesHigh,
  };

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    debrisManager = DebrisManager(maxActive: maxDebris);
    particleSystem = DemolitionParticleSystem(maxParticles: maxParticles)
      ..rainEnabled = worldDef.weather == 'rain';

    world.add(IndustrialBackdrop(worldDef: worldDef));
    world.add(GroundComponent(worldDef: worldDef));
    world.add(particleSystem);

    await _spawnBuilding();
    await _spawnMachine(progress.selectedMachine);

    // Frame whole site nicely on launch
    camera.viewfinder.position = Vector2(9.2, GameConstants.groundY - 3.6);
    camera.viewfinder.zoom = 1.0;
    _targetZoom = 1.0;
  }

  Future<void> _spawnBuilding() async {
    final generated = _generator.generate(
      world: world,
      mission: mission,
      onComponentDestroyed: _handleComponentDestroyed,
    );
    _structure.addAll(generated.components);
    _totalDemolishable = generated.totalDemolishable;
    for (final c in generated.components) {
      await world.add(c);
    }
    // Wait until bodies are created before attaching Forge2D WeldJoints
    await Future.wait(generated.components.map((c) => c.loaded));
    _generator.connectJoints(world, _structure);
  }

  Future<void> _spawnMachine(MachineType type) async {
    activeMachine?.removeFromParent();
    final powerMult = UpgradeStatHelper.multiplier(
      progress.upgradeLevel(type, UpgradeCategory.hydraulicPower) +
          progress.upgradeLevel(type, UpgradeCategory.attachmentStrength),
    );
    final speedMult = UpgradeStatHelper.multiplier(
      progress.upgradeLevel(type, UpgradeCategory.enginePower),
    );
    final fuelMult = UpgradeStatHelper.multiplier(
      progress.upgradeLevel(type, UpgradeCategory.fuelEfficiency),
    );
    final durMult = UpgradeStatHelper.multiplier(
      progress.upgradeLevel(type, UpgradeCategory.durability),
    );
    final nightLights = worldDef.timeOfDay == TimeOfDayMode.night;

    switch (type) {
      case MachineType.wreckingCrane:
        activeMachine = WreckingCraneMachine(
          world: world,
          spawnPos: Vector2(0.0, GameConstants.groundY - 1.2),
          particles: particleSystem,
          powerMultiplier: powerMult,
          speedMultiplier: speedMult,
          fuelEfficiencyMultiplier: fuelMult,
          durabilityMultiplier: durMult,
          headlightsEnabled: nightLights,
        );
      case MachineType.bulldozer:
        activeMachine = BulldozerMachine(
          world: world,
          spawnPos: _machineSpawn.clone(),
          particles: particleSystem,
          debris: debrisManager,
          powerMultiplier: powerMult,
          speedMultiplier: speedMult,
          fuelEfficiencyMultiplier: fuelMult,
          durabilityMultiplier: durMult,
          headlightsEnabled: nightLights,
        );
      case MachineType.wheelLoader:
      case MachineType.dumpTruck:
        activeMachine = HaulerMachine(
          world: world,
          spawnPos: _machineSpawn.clone(),
          debris: debrisManager,
          onMaterialCollected: _recordCollectedMaterial,
          machineType: type,
          powerMultiplier: powerMult,
          speedMultiplier: speedMult,
          fuelEfficiencyMultiplier: fuelMult,
          durabilityMultiplier: durMult,
          headlightsEnabled: nightLights,
        );
      default:
        final exc = ExcavatorMachine(
          world: world,
          spawnPos: _machineSpawn.clone(),
          particles: particleSystem,
          debris: debrisManager,
          attachment: progress.selectedAttachment,
          onImpactFeedback: _handleImpactFeedback,
          onMaterialCollected: _recordCollectedMaterial,
          powerMultiplier: powerMult,
          speedMultiplier: speedMult,
          fuelEfficiencyMultiplier: fuelMult,
          durabilityMultiplier: durMult,
          headlightsEnabled: nightLights,
        )..structuralTargets = () => _structure;
        activeMachine = exc;
    }

    if (mission.fuelLimit != null) {
      activeMachine!.maxFuel = mission.fuelLimit!;
      activeMachine!.fuel = mission.fuelLimit!;
    }
    await world.add(activeMachine!);
  }

  void _handleComponentDestroyed(StructuralComponent c) {
    if (c.role == StructuralRole.protectedNeighbor) {
      _protectedIntact = false;
      return;
    }
    if (c.role == StructuralRole.foundation) return;

    _destroyedCount++;
    _recordCollectedMaterial(c.materialType);

    final pos = c.body.position.clone();
    final debrisCount = c.materialType == MaterialType.glass ? 6 : 4;
    debrisManager.spawnBurst(
      parent: world,
      origin: pos,
      materialType: c.materialType,
      count: debrisCount,
      baseVelocity: c.body.linearVelocity,
    );
    particleSystem.emitDust(pos, count: 6, scale: 1.15);
    if (c.materialType == MaterialType.steel) {
      particleSystem.emitSparks(pos, count: 8);
    }
    _shakeMag = math.max(_shakeMag, 0.24);
    haptics.medium();
    audio.playImpact(c.materialType, 0.85);

    if (_destroyedCount % 6 == 0) {
      _autoSlowMo = 0.45;
      audio.playRubbleCollapse();
    }
  }

  void _handleImpactFeedback(MaterialType mat, double intensity, Vector2 point) {
    _shakeMag = math.max(_shakeMag, intensity * 0.14);
    if (intensity > 0.65) haptics.light();
    audio.playImpact(mat, intensity);
  }

  void _recordCollectedMaterial(MaterialType mat) {
    _collectedMaterials[mat] = (_collectedMaterials[mat] ?? 0) + 1;
  }

  int get destructionPct {
    if (_totalDemolishable <= 0) return 0;
    return ((_destroyedCount / _totalDemolishable) * 100).round().clamp(0, 100);
  }

  void switchAttachment(ExcavatorAttachment att) {
    progress.selectedAttachment = att;
    final m = activeMachine;
    if (m is ExcavatorMachine) {
      m.attachment = att;
    }
  }

  Future<void> switchMachine(MachineType type) async {
    progress.selectedMachine = type;
    await _spawnMachine(type);
  }

  void resetVehicle() => activeMachine?.resetToSpawn(_machineSpawn);

  void toggleCameraMode() => _cameraFollowMachine = !_cameraFollowMachine;

  void toggleSlowMo() => _slowMo = !_slowMo;

  void toggleDebugJoints() => _debugJoints = !_debugJoints;

  void adjustZoom(double delta) {
    _targetZoom = (_targetZoom + delta).clamp(0.55, 1.85);
  }

  void panCamera(Vector2 worldDelta) {
    if (!_cameraFollowMachine) {
      camera.viewfinder.position += worldDelta;
    }
  }

  void _pollHitEvents() {
    final hits = world.physicsWorld.contactEvents.hit;
    for (final ev in hits) {
      if (ev.approachSpeed < 2.2) continue;
      final a = ev.shapeA.userData;
      final b = ev.shapeB.userData;
      final dmg = (ev.approachSpeed - 2.0) * 9.5;
      if (a is StructuralComponent && !a.destroyed && a.role != StructuralRole.foundation) {
        a.applyDamage(dmg);
        if (ev.approachSpeed > 4.2) {
          particleSystem.emitDust(ev.point, count: 2, scale: 0.6);
          audio.playImpact(a.materialType, (ev.approachSpeed / 12.0).clamp(0.2, 1.0));
        }
      }
      if (b is StructuralComponent && !b.destroyed && b.role != StructuralRole.foundation) {
        b.applyDamage(dmg);
      }
    }
  }

  void _checkMissionCompletion() {
    if (_missionFinished || mission.type == MissionType.sandbox) return;
    final timeExpired = mission.timeLimitSeconds != null && _elapsed >= mission.timeLimitSeconds!;
    final targetMet = destructionPct >= mission.destructionTargetPct;

    if (targetMet && destructionPct >= mission.destructionTargetPct + 8 || timeExpired) {
      _finishMission(targetMet);
    }
  }

  void finishEarlyIfComplete() {
    if (_missionFinished) return;
    if (destructionPct >= mission.destructionTargetPct) {
      _finishMission(true);
    }
  }

  void _finishMission(bool succeeded) {
    _missionFinished = true;
    final pct = destructionPct;
    final stars = !succeeded
        ? 0
        : (pct >= mission.destructionTargetPct + 12 && _protectedIntact
              ? 3
              : (pct >= mission.destructionTargetPct + 5 ? 2 : 1));
    audio.playMissionComplete();
    onMissionComplete(
      MissionResultData(
        mission: mission,
        destructionPct: pct,
        stars: stars,
        blocksDestroyed: _destroyedCount,
        collectedMaterials: Map.unmodifiable(_collectedMaterials),
        protectedIntact: _protectedIntact,
        elapsedSeconds: _elapsed,
      ),
    );
  }

  @override
  void update(double dt) {
    final clampedDt = dt.clamp(0.0, GameConstants.maxFrameDelta);
    if (_autoSlowMo > 0) _autoSlowMo = math.max(0, _autoSlowMo - clampedDt);
    final timeScale = (_slowMo || _autoSlowMo > 0) ? 0.32 : 1.0;
    final simDt = clampedDt * timeScale;

    if (!paused && !_missionFinished) {
      _elapsed += simDt;
      activeMachine?.applyInput(controlInput, simDt);
    }

    super.update(simDt);

    _pollHitEvents();
    _checkMissionCompletion();

    // Smooth camera follow + zoom + impact shake
    _currentZoom += (_targetZoom - _currentZoom) * math.min(1.0, clampedDt * 6.0);
    camera.viewfinder.zoom = _currentZoom;

    if (_cameraFollowMachine && activeMachine != null) {
      final focus = activeMachine!.focusPoint;
      final cur = camera.viewfinder.position;
      // Blend toward center of site so building remains well framed
      final desired = Vector2((focus.x * 0.55 + 10.5 * 0.45), GameConstants.groundY - 4.2);
      final sx = _shakeMag > 0.01 ? (_rng.nextDouble() - 0.5) * _shakeMag : 0.0;
      final sy = _shakeMag > 0.01 ? (_rng.nextDouble() - 0.5) * _shakeMag : 0.0;
      camera.viewfinder.position = cur + (desired - cur) * math.min(1.0, clampedDt * 4.5) + Vector2(sx, sy);
    }
    if (_shakeMag > 0) _shakeMag = math.max(0, _shakeMag - clampedDt * 1.8);

    // Throttled HUD snapshot push (~6 Hz) — zero GetX spam per physics frame!
    _hudTimer += clampedDt;
    if (_hudTimer >= 0.16 && onHudTick != null) {
      _hudTimer = 0;
      final m = activeMachine;
      final rem = mission.timeLimitSeconds != null
          ? math.max(0, (mission.timeLimitSeconds! - _elapsed).ceil())
          : null;
      final collected = _collectedMaterials.values.fold(0, (a, b) => a + b);
      onHudTick!(
        HudSnapshot(
          destructionPct: destructionPct,
          fuelPct: m == null ? 100 : ((m.fuel / m.maxFuel) * 100).round().clamp(0, 100),
          remainingSeconds: rem,
          blocksRemaining: math.max(0, _totalDemolishable - _destroyedCount),
          totalBlocks: _totalDemolishable,
          debrisCount: debrisManager.activeCount,
          collectedCount: collected,
          machineName: m?.spec.shortName ?? 'Excavator',
          attachment: progress.selectedAttachment,
          protectedIntact: _protectedIntact,
          slowMoActive: _slowMo || _autoSlowMo > 0,
        ),
      );
    }
  }

  bool get debugJointsEnabled => _debugJoints;
}
