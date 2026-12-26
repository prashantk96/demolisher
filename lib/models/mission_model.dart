import 'machine_model.dart';
import 'material_type.dart';

enum MissionType {
  completeDemolition,
  partialDemolition,
  selectiveWall,
  debrisClearance,
  materialRecycling,
  timedDemolition,
  limitedFuel,
  precisionDemolition,
  equipmentChallenge,
  protectNeighbor,
  sandbox,
}

class MissionDefinition {
  const MissionDefinition({
    required this.id,
    required this.index,
    required this.worldId,
    required this.title,
    required this.type,
    required this.contractValue,
    required this.bonusReward,
    required this.destructionTargetPct,
    required this.seed,
    required this.floors,
    required this.rooms,
    required this.difficulty,
    this.timeLimitSeconds,
    this.fuelLimit,
    this.requiredMachine,
    this.hasProtectedStructure = false,
    this.primaryMaterial = MaterialType.concrete,
    this.optionalObjective = 'Finish with under 30% damage to machinery',
    this.clientName = 'City Works Department',
    this.targetWhat = 'Condemned multi-storey structure',
    this.storyWhy = 'Clear the unsafe lot to make way for civic redevelopment.',
    this.methodHow = 'Weaken load-bearing base columns, then collapse the upper bays.',
    this.tacticalSteps = const [
      'Inspect base columns and interior TNT drums',
      'Weaken lower supports to trigger a controlled drop',
      'Sweep fallen bays until you meet the clearance target',
    ],
    this.recommendedTool = 'jcb',
    this.foremanCallout = 'Perimeter is clear, crew is standing by. Bring it down clean!',
    this.debriefNote = 'Site cleared safely. Redevelopment crews move in tomorrow morning.',
  });

  final String id;
  final int index;
  final String worldId;
  final String title;
  final MissionType type;
  final int contractValue;
  final int bonusReward;
  final int destructionTargetPct;
  final int seed;
  final int floors;
  final int rooms;
  final int difficulty; // 1..10
  final int? timeLimitSeconds;
  final double? fuelLimit;
  final MachineType? requiredMachine;
  final bool hasProtectedStructure;
  final MaterialType primaryMaterial;
  final String optionalObjective;
  final String clientName;
  final String targetWhat;
  final String storyWhy;
  final String methodHow;
  final List<String> tacticalSteps;
  final String recommendedTool; // 'jcb' | 'ball' | 'breaker' | 'cannon' | 'c4' | 'dozer'
  final String foremanCallout;
  final String debriefNote;

  String get typeLabel => switch (type) {
    MissionType.completeDemolition => 'Complete Demo',
    MissionType.partialDemolition => 'Partial Demo',
    MissionType.selectiveWall => 'Selective Wall',
    MissionType.debrisClearance => 'Debris Clearance',
    MissionType.materialRecycling => 'Recycling Run',
    MissionType.timedDemolition => 'Timed Contract',
    MissionType.limitedFuel => 'Fuel Challenge',
    MissionType.precisionDemolition => 'Precision Demo',
    MissionType.equipmentChallenge => 'Machine Spec',
    MissionType.protectNeighbor => 'Protect Neighbor',
    MissionType.sandbox => 'Sandbox',
  };
}
