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
    clientName: 'Your Own Test Yard',
    targetWhat: '2-storey brick training structure with interior TNT barrels and a build-ready pad.',
    storyWhy: 'Test new tactics, stack your own custom walls, and dial in C4 placement without burning fuel or risking client fines.',
    methodHow: 'Switch freely between Cannon, Wrecking Ball, C4, Breaker, Dozer, Quake, and Build mode.',
    tacticalSteps: [
      'Stack custom brick, steel, glass, or TNT structures in Build mode',
      'Test chain collapses with C4, Cannon shells, or Quake 7.5',
      'Cycle Hero, Excavator, and Crew cameras to inspect the aftermath',
    ],
    recommendedTool: 'c4',
    foremanCallout: 'No deadlines, no fines—this yard is yours. Test whatever crazy drop you want!',
    debriefNote: 'Training run logged. Take what you learned out into live contracts.',
  );

  static String _toolLabel(String tool) => switch (tool) {
    'jcb' => 'JCB Excavator (Free)',
    'ball' => 'Wrecking Crane (Free)',
    'breaker' => 'Hydraulic Breaker (Free)',
    'c4' => 'C4 Charges (Ad Unlock)',
    'dozer' => 'Bulldozer (Ad/Owned)',
    _ => 'Demolition Cannon (Ad Unlock)',
  };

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
      'suburb': ['Elm Street House', 'Oakwood Duplex', 'Maple Garage', 'Corner Shop', 'Cedar Villa', 'Pine Cottage'],
      'industrial': ['Foundry Bay', 'Steel Mill Annex', 'Cargo Shed', 'Boiler House', 'Pipe Depot', 'Turbine Hall'],
      'urban': ['Central Office Block', 'Metro Annex', 'Plaza Parking Deck', 'Tower North', 'Transit Wing', 'Market Lofts'],
      'mountain': ['Ridge Outpost', 'Quarry Control', 'Pass Lodge', 'Tunnel Portal', 'Alpine Depot', 'Crest Shed'],
      'mega': ['Reactor Shell', 'Hangar Alpha', 'Grain Silo Complex', 'Port Terminal', 'Stadium Rib Frame', 'Drydock Tower'],
      'disaster': ['Sector A Ruin', 'Overpass Pier', 'Collapsed Wing', 'North Rubble Block', 'Storm Lot', 'Quake Site'],
    };
    const worldWhys = {
      'suburb': [
        'Spring flooding undermined the rear footing; clearing this lot opens ground for a neighborhood clinic.',
        'Termite damage and shifting clay condemned this structure. The council is building a public pocket park here.',
        'City inspectors flagged severe bow cracks in the facade—bring it down before a windstorm does.',
        'Retiring owners donated the parcel for affordable starter homes once the old shell is cleared.',
      ],
      'industrial': [
        'Corroded roof trusses threaten nearby fuel lines. Salvage the steel to fund a solar-assembly plant.',
        'Decades of vibration split the concrete foundation. Clearing this bay opens the rail spur expansion.',
        'City environmental crews require the rusted shell dismantled before soil remediation can start.',
        'An obsolete plant occupying prime riverfront freight access—take it down and recycle every ton.',
      ],
      'urban': [
        'The 1970s frame fails modern seismic codes; a new mass-transit hub replaces this block next spring.',
        'Cracked curtain-wall anchors endanger pedestrians below. Precision demolition keeps neighboring offices open.',
        'Downtown housing shortages require replacing this low-rise deck with a mixed-use residential tower.',
        'Aging structural slabs block emergency lane widening along the central avenue.',
      ],
      'mountain': [
        'Rockslides cracked the support piers. Clearing this structure secures the new alpine freight tunnel.',
        'Unstable snow loads buckled the upper rafters; clear the pad before winter locks down the pass.',
        'The old quarry depot sits directly in the alignment of the regional flood-diversion spillway.',
        'High-altitude freeze-thaw cycles shattered the masonry—dismantle it safely before debris hits the switchback.',
      ],
      'mega': [
        'Decommissioned decades ago, this giant frame is scheduled for night-shift removal so shipping resumes at dawn.',
        'Insurance underwriters ordered the weakened superstructure dropped before hurricane season peaks.',
        'Port automation requires clearing this obsolete bay to install electric gantry cranes.',
        'Structural fatigue across the upper span makes retrofitting impossible—bring it down in one clean sequence.',
      ],
      'disaster': [
        'Last night\'s coastal storm left leaning walls hanging over the main ambulance corridor. Clear it immediately.',
        'Aftershocks shattered the ground-floor columns—collapse the remaining bays safely before anyone enters.',
        'Blocked supply routes are delaying shelter crews. Break apart the buckled ruin and open the road.',
        'Severe waterlogging doubled roof weight; controlled drop is the only safe way to clear the rescue zone.',
      ],
    };
    const worldDebriefs = {
      'suburb': [
        'Lot graded clean—Oakwood families get their new clinic site on Monday.',
        'Neighborhood road reopened and local council signed off ahead of schedule.',
      ],
      'industrial': [
        'Salvage haulers loaded the scrap steel; clean-energy contractors mobilize next week.',
        'Industrial pad cleared with zero safety incidents—Trust unlocked higher-tier bids.',
      ],
      'urban': [
        'Downtown block dropped neatly inside the barrier tape. Transit construction starts Friday.',
        'Skyline cleared with commuter lanes intact—Metro Authority is singing your praises.',
      ],
      'mountain': [
        'Ridge pad cleared before the fog thickened—freight tunnel teams can blast through safely.',
        'Alpine route secured for winter supply convoys.',
      ],
      'mega': [
        'Massive frame brought down before sunrise. Port cranes are back online on schedule!',
        'Night-ops takedown complete—your crew just earned legendary contractor status.',
      ],
      'disaster': [
        'Rescue corridor reopened and heavy rubble pushed clear. Emergency convoys are rolling through!',
        'Hazard neutralized in heavy rain—Civil Response Unit commended your crew.',
      ],
    };

    var globalIdx = 1;
    for (final world in WorldCatalog.worlds) {
      final mats = worldMaterials[world.id] ?? [MaterialType.concrete];
      final names = worldPrefixes[world.id] ?? ['Contract'];
      final whys = worldWhys[world.id] ?? ['Clear this condemned structure for civic redevelopment.'];
      final debriefs = worldDebriefs[world.id] ?? ['Site cleared safely. Next contract unlocked.'];

      for (var i = 0; i < 18; i++) {
        final type = (world.index == 0 && i == 0)
            ? MissionType.completeDemolition
            : missionCycle[(world.index * 3 + i) % missionCycle.length];
        final difficulty = (1 + world.index * 1.5 + (i / 4)).floor().clamp(1, 10);
        final floors = (world.index == 0 && i == 0)
            ? 3
            : (3 + (i % 3) + (world.index ~/ 2)).clamp(3, 6);
        final rooms = (2 + (i % 2) + (world.index >= 1 ? 1 : 0)).clamp(2, 4);
        final mat = mats[i % mats.length];
        // Recommended reward economy:
        // Small house (suburb): 500 | Apartment (urban): 1,500 |
        // Industrial / mountain: 4,000 | Skyscraper / mega / disaster: 15,000
        final baseByWorld = switch (world.id) {
          'suburb' => 500,
          'urban' => 1500,
          'industrial' => 4000,
          'mountain' => 4000,
          'mega' => 15000,
          'disaster' => 15000,
          _ => 500,
        };
        final stepScale = (baseByWorld * 0.045 * i).round();
        final value = baseByWorld + stepScale;
        final bonus = (value * 0.50).round(); // +50% perfect demolition bonus
        final target = switch (type) {
          MissionType.partialDemolition => 68,
          MissionType.selectiveWall => 58,
          MissionType.precisionDemolition => 74,
          MissionType.protectNeighbor => 76,
          _ => 84,
        };
        final timeLimit = type == MissionType.timedDemolition ? (65 + floors * 14) : null;
        final fuelLimit = type == MissionType.limitedFuel ? (42.0 + floors * 8.0) : null;
        final reqMachine = type == MissionType.equipmentChallenge
            ? (i.isEven ? MachineType.bulldozer : MachineType.wreckingCrane)
            : null;
        final baseName = names[i % names.length];

        // Choose recommended FREE 3D tool (JCB, Crane, Breaker) to match the contract's tactical problem
        final recTool = switch (type) {
          MissionType.selectiveWall || MissionType.precisionDemolition => 'breaker',
          MissionType.debrisClearance => 'jcb',
          MissionType.equipmentChallenge => reqMachine == MachineType.bulldozer ? 'jcb' : 'ball',
          MissionType.timedDemolition => 'ball',
          MissionType.limitedFuel => 'breaker',
          _ => i % 3 == 0 ? 'jcb' : (i % 3 == 1 ? 'ball' : 'breaker'),
        };

        final targetWhat =
            '$floors-storey, $rooms-bay ${MaterialCatalog.of(mat).label.toLowerCase()} $baseName '
            'with interior TNT demolition drums${type == MissionType.protectNeighbor ? ' beside an active protected building' : ''}.';

        final storyWhy = whys[(i + world.index) % whys.length];

        final methodHow = switch (type) {
          MissionType.protectNeighbor =>
            'Surgical drop! Walk to the Breaker or JCB outside, knock out the FAR side away from the green-shielded neighbor so the tower tilts inward cleanly.',
          MissionType.timedDemolition =>
            'Fast sequence: climb the free Wrecking Crane or drive the JCB straight into lower columns to trigger a chain collapse under ${timeLimit}s.',
          MissionType.limitedFuel =>
            'Conserve fuel: walk to the Hydraulic Breaker rig and fracture load-bearing base piers directly—or unlock C4 via an optional ad.',
          MissionType.selectiveWall =>
            'Controlled strip-out: operate the free Hydraulic Breaker rig on upper infill walls and glass bays to reach $target% cleanly.',
          MissionType.debrisClearance =>
            'Drive in and clear: hop into the free JCB (or unlock the Bulldozer via ad/garage) and push through collapsed masonry until $target% is down.',
          MissionType.materialRecycling =>
            'Salvage priority: break bays cleanly with ${_toolLabel(recTool)} so steel, brick, and concrete go straight to recycling.',
          MissionType.precisionDemolition =>
            'Bottom-up collapse: knock out corner load-bearing columns in sequence so gravity pancakes every upper floor.',
          _ =>
            'Walk up to your free ${_toolLabel(recTool)} outside the site, clear ground-floor columns, and chain into interior TNT barrels (or watch an ad for Cannon/Dozer/C4).',
        };

        final tacticalSteps = <String>[
          if (type == MissionType.protectNeighbor)
            'Avoid blasting near the green-shielded neighboring building'
          else if (recTool == 'jcb')
            'Walk to the free JCB outside, press GET IN, and dig the ground-floor columns'
          else if (recTool == 'ball')
            'Walk to the free Crane pad, press CLIMB CRANE, and swing into mid-span columns'
          else if (recTool == 'breaker')
            'Walk to the free Breaker rig, press OPERATE, and chip base columns & glass bays'
          else
            'Unlock Cannon, Dozer, or C4 via optional ad for extra demolition firepower',
          if (type == MissionType.timedDemolition)
            'Chain base column collapses fast to beat the ${timeLimit}s timer'
          else if (type == MissionType.limitedFuel)
            'Watch the fuel bar—one smart TNT chain saves half your tank'
          else
            'Trigger interior TNT barrels for a massive chain-combo collapse',
          'Reach $target% cleared (or ${target + 12}% for 3 stars & bonus cash)',
        ];

        final foremanCallout = switch (type) {
          MissionType.protectNeighbor =>
            'Foreman Marcus: "Green building next door is occupied—keep your blasts tight and away from that wall!"',
          MissionType.timedDemolition =>
            'Foreman Marcus: "City shut this road for ${timeLimit}s flat. Wire the base and drop it fast!"',
          MissionType.limitedFuel =>
            'Foreman Marcus: "Supply truck\'s stuck in traffic—you\'re running on limited diesel. Make every hit count!"',
          _ =>
            'Foreman Marcus: "Hard hats on, crew\'s behind the barriers. Target is $baseName—let\'s bring it down clean!"',
        };

        list.add(
          MissionDefinition(
            id: '${world.id}_${i + 1}',
            index: globalIdx++,
            worldId: world.id,
            title: '$baseName #${i + 1}',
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
            primaryMaterial: mat,
            optionalObjective: type == MissionType.protectNeighbor
                ? 'Keep neighbouring building intact'
                : 'Clear above ${target + 12}% for 3 stars',
            clientName: world.clientOrg,
            targetWhat: targetWhat,
            storyWhy: storyWhy,
            methodHow: methodHow,
            tacticalSteps: tacticalSteps,
            recommendedTool: recTool,
            foremanCallout: foremanCallout,
            debriefNote: debriefs[i % debriefs.length],
          ),
        );
      }
    }
    return List.unmodifiable(list);
  }
}
