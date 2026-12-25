import '../models/machine_model.dart';
import '../models/material_type.dart';
import '../models/mission_model.dart';
import '../models/world_model.dart';

/// Generates a deterministic, data-driven catalog of 108 expandable missions
/// across all 6 worlds (18 contracts per world) plus Sandbox mode.
class MissionRepository {
  MissionRepository() : _missions = _buildCatalog();

  final List<MissionDefinition> _missions;

  List<MissionDefinition> get allMissions => _missions;

  List<MissionDefinition> byWorld(String worldId) =>
      _missions.where((m) => m.worldId == worldId).toList(growable: false);

  MissionDefinition byId(String id) =>
      _missions.firstWhere((m) => m.id == id, orElse: () => _missions.first);

  MissionDefinition get sandboxMission => const MissionDefinition(
    id: 'sandbox_yard',
    index: 0,
    worldId: 'suburb',
    title: 'Sandbox Demolition Yard',
    type: MissionType.sandbox,
    contractValue: 0,
    bonusReward: 0,
    destructionTargetPct: 0,
    seed: 1337,
    floors: 2,
    rooms: 2,
    difficulty: 1,
    primaryMaterial: MaterialType.brick,
    optionalObjective: 'Experiment freely with machines & physics',
  );

  static List<MissionDefinition> _buildCatalog() {
    final list = <MissionDefinition>[];
    const missionCycle = [
      MissionType.completeDemolition,
      MissionType.partialDemolition,
      MissionType.materialRecycling,
      MissionType.timedDemolition,
      MissionType.selectiveWall,
      MissionType.debrisClearance,
      MissionType.limitedFuel,
      MissionType.precisionDemolition,
      MissionType.protectNeighbor,
      MissionType.equipmentChallenge,
    ];
    const worldMaterials = {
      'suburb': [MaterialType.brick, MaterialType.wood, MaterialType.concrete],
      'industrial': [MaterialType.steel, MaterialType.concrete, MaterialType.brick],
      'urban': [MaterialType.concrete, MaterialType.glass, MaterialType.steel],
      'mountain': [MaterialType.concrete, MaterialType.wood, MaterialType.brick],
      'mega': [MaterialType.steel, MaterialType.concrete, MaterialType.glass],
      'disaster': [MaterialType.mixedWaste, MaterialType.concrete, MaterialType.brick],
    };
    const worldPrefixes = {
      'suburb': ['Elm Street', 'Oakwood', 'Maple Garage', 'Corner Shop', 'Cedar Villa', 'Pine Cottage'],
      'industrial': ['Foundry Bay', 'Steel Mill', 'Cargo Shed', 'Boiler Annex', 'Pipe Depot', 'Turbine Hall'],
      'urban': ['Central Block', 'Metro Annex', 'Plaza Deck', 'Tower North', 'Transit Wing', 'Market Lofts'],
      'mountain': ['Ridge Outpost', 'Quarry Office', 'Pass Lodge', 'Tunnel Portal', 'Alpine Depot', 'Crest Shed'],
      'mega': ['Reactor Shell', 'Hangar Alpha', 'Grain Silo', 'Port Terminal', 'Stadium Rib', 'Drydock Frame'],
      'disaster': ['Sector A Ruin', 'Overpass Pier', 'Collapsed Wing', 'North Rubble', 'Storm Lot', 'Quake Site'],
    };

    var globalIdx = 1;
    for (final world in WorldCatalog.worlds) {
      final mats = worldMaterials[world.id] ?? [MaterialType.concrete];
      final names = worldPrefixes[world.id] ?? ['Contract'];
      for (var i = 0; i < 18; i++) {
        final type = (world.index == 0 && i == 0)
            ? MissionType.completeDemolition
            : missionCycle[(world.index * 3 + i) % missionCycle.length];
        final difficulty = (1 + world.index * 1.5 + (i / 4)).floor().clamp(1, 10);
        final floors = (world.index == 0 && i == 0)
            ? 2
            : (2 + (i % 3) + (world.index ~/ 2)).clamp(2, 5);
        final rooms = (2 + (i % 2) + (world.index >= 2 ? 1 : 0)).clamp(2, 4);
        final value = 650 + world.index * 950 + i * 180 + floors * 140;
        final bonus = (value * 0.35).round();
        final target = switch (type) {
          MissionType.partialDemolition => 50,
          MissionType.selectiveWall => 40,
          MissionType.precisionDemolition => 60,
          MissionType.protectNeighbor => 65,
          _ => 72,
        };
        final timeLimit = type == MissionType.timedDemolition ? (90 + floors * 18) : null;
        final fuelLimit = type == MissionType.limitedFuel ? (55.0 + floors * 10.0) : null;
        final reqMachine = type == MissionType.equipmentChallenge
            ? (i.isEven ? MachineType.bulldozer : MachineType.wreckingCrane)
            : null;
        list.add(
          MissionDefinition(
            id: '${world.id}_${i + 1}',
            index: globalIdx++,
            worldId: world.id,
            title: '${names[i % names.length]} #${i + 1}',
            type: type,
            contractValue: value,
            bonusReward: bonus,
            destructionTargetPct: target,
            seed: (world.index + 1) * 10000 + (i + 1) * 137,
            floors: floors,
            rooms: rooms,
            difficulty: difficulty,
            timeLimitSeconds: timeLimit,
            fuelLimit: fuelLimit,
            requiredMachine: reqMachine,
            hasProtectedStructure: type == MissionType.protectNeighbor,
            primaryMaterial: mats[i % mats.length],
            optionalObjective: type == MissionType.protectNeighbor
                ? 'Keep neighbouring building intact'
                : 'Clear above ${target + 12}% for 3 stars',
          ),
        );
      }
    }
    return List.unmodifiable(list);
  }
}
