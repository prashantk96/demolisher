enum MachineType {
  excavator,
  wreckingCrane,
  bulldozer,
  wheelLoader,
  dumpTruck,
  miniExcavator,
  hydraulicBreaker,
  heavyExcavator,
  skidSteer,
  mobileCrusher,
  highReachExcavator,
  recyclingMachine,
  heavyTransportTruck,
  megaDemolition,
}

enum ExcavatorAttachment {
  bucket,
  breaker,
  grapple,
  crusher,
}

enum UpgradeCategory {
  enginePower,
  hydraulicPower,
  trackTraction,
  attachmentStrength,
  fuelEfficiency,
  durability,
  operatingSpeed,
  stability,
  cargoCapacity,
  bucketCapacity,
}

class MachineSpec {
  const MachineSpec({
    required this.type,
    required this.name,
    required this.shortName,
    required this.role,
    required this.unlockCost,
    required this.unlockLevel,
    required this.fuelCapacity,
    required this.fuelBurnRate,
    required this.basePower,
    required this.baseSpeed,
    required this.baseDurability,
    required this.baseCargoCapacity,
    required this.isPlayableInArena,
    required this.strengths,
    required this.weaknesses,
    this.isCoreMilestone = false,
  });

  final MachineType type;
  final String name;
  final String shortName;
  final String role;
  final int unlockCost;
  final int unlockLevel;
  final double fuelCapacity;
  final double fuelBurnRate;
  final double basePower;
  final double baseSpeed;
  final double baseDurability;
  final int baseCargoCapacity;
  final bool isPlayableInArena;
  final String strengths;
  final String weaknesses;
  final bool isCoreMilestone;
}

class MachineCatalog {
  MachineCatalog._();

  static const List<MachineSpec> all = [
    // --- Core 6-Stage Unlock Progression (Lv.1 -> Lv.50) ---
    MachineSpec(
      type: MachineType.miniExcavator,
      name: 'Mini Excavator',
      shortName: 'Mini Excavator',
      role: 'Small residential contracts',
      unlockCost: 0,
      unlockLevel: 1,
      fuelCapacity: 70,
      fuelBurnRate: 0.9,
      basePower: 0.85,
      baseSpeed: 1.3,
      baseDurability: 80,
      baseCargoCapacity: 0,
      isPlayableInArena: true,
      isCoreMilestone: true,
      strengths: 'Free starter rig; low fuel burn for small residential jobs',
      weaknesses: 'Weak against thick reinforced concrete and steel',
    ),
    MachineSpec(
      type: MachineType.hydraulicBreaker,
      name: 'Hydraulic Breaker',
      shortName: 'Hydraulic Breaker',
      role: 'Reinforced concrete',
      unlockCost: 5000,
      unlockLevel: 5,
      fuelCapacity: 110,
      fuelBurnRate: 1.55,
      basePower: 1.65,
      baseSpeed: 1.05,
      baseDurability: 135,
      baseCargoCapacity: 0,
      isPlayableInArena: true,
      isCoreMilestone: true,
      strengths: 'High-frequency chisel shatters reinforced concrete columns',
      weaknesses: 'Short reach compared with cranes and high-reach rigs',
    ),
    MachineSpec(
      type: MachineType.heavyExcavator,
      name: 'Heavy Excavator',
      shortName: 'Heavy Excavator',
      role: 'Multi-storey buildings',
      unlockCost: 18000,
      unlockLevel: 12,
      fuelCapacity: 165,
      fuelBurnRate: 2.5,
      basePower: 2.2,
      baseSpeed: 0.9,
      baseDurability: 210,
      baseCargoCapacity: 0,
      isPlayableInArena: false,
      isCoreMilestone: true,
      strengths: 'Crushes multi-storey frames and reinforced slabs effortlessly',
      weaknesses: 'High fuel and operating costs',
    ),
    MachineSpec(
      type: MachineType.wreckingCrane,
      name: 'Wrecking Ball Crane',
      shortName: 'Wrecking Crane',
      role: 'Large structural collapses',
      unlockCost: 45000,
      unlockLevel: 20,
      fuelCapacity: 120,
      fuelBurnRate: 1.9,
      basePower: 2.6,
      baseSpeed: 0.72,
      baseDurability: 160,
      baseCargoCapacity: 0,
      isPlayableInArena: true,
      isCoreMilestone: true,
      strengths: 'Massive momentum-based ball impacts trigger chain collapses',
      weaknesses: 'Slow travel, reduced stability on heavy swings',
    ),
    MachineSpec(
      type: MachineType.highReachExcavator,
      name: 'High-Reach Excavator',
      shortName: 'High-Reach',
      role: 'Industrial and high-rise contracts',
      unlockCost: 120000,
      unlockLevel: 35,
      fuelCapacity: 190,
      fuelBurnRate: 3.1,
      basePower: 3.0,
      baseSpeed: 0.78,
      baseDurability: 195,
      baseCargoCapacity: 0,
      isPlayableInArena: false,
      isCoreMilestone: true,
      strengths: 'Extreme boom height for industrial and high-rise contracts',
      weaknesses: 'High tipping risk when fully extended',
    ),
    MachineSpec(
      type: MachineType.megaDemolition,
      name: 'Mega Demolition Machine',
      shortName: 'Mega Demo',
      role: 'Massive endgame structures',
      unlockCost: 300000,
      unlockLevel: 50,
      fuelCapacity: 260,
      fuelBurnRate: 3.8,
      basePower: 4.5,
      baseSpeed: 0.82,
      baseDurability: 340,
      baseCargoCapacity: 0,
      isPlayableInArena: false,
      isCoreMilestone: true,
      strengths: 'Colossal flagship rig built for skyscrapers and mega complexes',
      weaknesses: 'Requires endgame contract budgets to unlock and maintain',
    ),

    // --- Supporting Fleet & Classic Starter ---
    MachineSpec(
      type: MachineType.excavator,
      name: 'CAT-120 Hydraulic Excavator',
      shortName: 'Excavator',
      role: 'Primary Demolition',
      unlockCost: 0,
      unlockLevel: 1,
      fuelCapacity: 100,
      fuelBurnRate: 1.6,
      basePower: 1.0,
      baseSpeed: 1.0,
      baseDurability: 100,
      baseCargoCapacity: 0,
      isPlayableInArena: true,
      strengths: 'Versatile articulated arm with 4 attachments',
      weaknesses: 'Moderate reach and low-power starting hydraulics',
    ),
    MachineSpec(
      type: MachineType.bulldozer,
      name: 'Dozer D8 Site Pusher',
      shortName: 'Bulldozer',
      role: 'Ground Clearing & Ramming',
      unlockCost: 3200,
      unlockLevel: 3,
      fuelCapacity: 115,
      fuelBurnRate: 1.8,
      basePower: 1.5,
      baseSpeed: 1.15,
      baseDurability: 150,
      baseCargoCapacity: 0,
      isPlayableInArena: true,
      strengths: 'High traction, front blade plows heavy rubble piles',
      weaknesses: 'Limited vertical reach against upper floors',
    ),
    MachineSpec(
      type: MachineType.skidSteer,
      name: 'BobCat S-65 Skid-Steer',
      shortName: 'Skid-Steer',
      role: 'Agile Cleanup',
      unlockCost: 2100,
      unlockLevel: 2,
      fuelCapacity: 65,
      fuelBurnRate: 1.0,
      basePower: 0.75,
      baseSpeed: 1.45,
      baseDurability: 85,
      baseCargoCapacity: 6,
      isPlayableInArena: false,
      strengths: 'Extreme agility for debris sorting',
      weaknesses: 'Low mass and blade power',
    ),
    MachineSpec(
      type: MachineType.wheelLoader,
      name: 'Loader WL-300',
      shortName: 'Wheel Loader',
      role: 'Debris Collection',
      unlockCost: 7500,
      unlockLevel: 6,
      fuelCapacity: 105,
      fuelBurnRate: 1.5,
      basePower: 1.2,
      baseSpeed: 1.35,
      baseDurability: 110,
      baseCargoCapacity: 12,
      isPlayableInArena: true,
      strengths: 'Fast loading bucket and smooth material scooping',
      weaknesses: 'Low demolition force on reinforced concrete',
    ),
    MachineSpec(
      type: MachineType.dumpTruck,
      name: 'HaulKing 22T Dump Truck',
      shortName: 'Dump Truck',
      role: 'Material Transport',
      unlockCost: 9500,
      unlockLevel: 8,
      fuelCapacity: 140,
      fuelBurnRate: 1.4,
      basePower: 1.1,
      baseSpeed: 1.5,
      baseDurability: 125,
      baseCargoCapacity: 30,
      isPlayableInArena: true,
      strengths: 'High cargo capacity and adjustable suspension',
      weaknesses: 'Not designed for direct wall demolition',
    ),
    MachineSpec(
      type: MachineType.heavyTransportTruck,
      name: 'Goliath HT-60 Haul',
      shortName: 'Heavy Truck',
      role: 'Bulk Hauling',
      unlockCost: 26000,
      unlockLevel: 15,
      fuelCapacity: 200,
      fuelBurnRate: 2.1,
      basePower: 1.4,
      baseSpeed: 1.35,
      baseDurability: 185,
      baseCargoCapacity: 70,
      isPlayableInArena: false,
      strengths: 'Massive haul capacity for mega contracts',
      weaknesses: 'Large turning footprint',
    ),
    MachineSpec(
      type: MachineType.mobileCrusher,
      name: 'CrushMax MC-900',
      shortName: 'Mobile Crusher',
      role: 'On-site Processing',
      unlockCost: 34000,
      unlockLevel: 18,
      fuelCapacity: 180,
      fuelBurnRate: 2.8,
      basePower: 2.0,
      baseSpeed: 0.55,
      baseDurability: 240,
      baseCargoCapacity: 45,
      isPlayableInArena: false,
      strengths: 'Converts rubble into high-value aggregate on site',
      weaknesses: 'Very slow relocation speed',
    ),
    MachineSpec(
      type: MachineType.recyclingMachine,
      name: 'EcoSort Pro-500',
      shortName: 'Recycler',
      role: 'Material Recovery',
      unlockCost: 62000,
      unlockLevel: 25,
      fuelCapacity: 150,
      fuelBurnRate: 2.0,
      basePower: 1.3,
      baseSpeed: 0.65,
      baseDurability: 200,
      baseCargoCapacity: 60,
      isPlayableInArena: false,
      strengths: 'Boosts material recovery yield across recycling runs',
      weaknesses: 'Stationary processing unit',
    ),
  ];

  static List<MachineSpec> get coreMilestones =>
      all.where((m) => m.isCoreMilestone).toList(growable: false);

  static MachineSpec byType(MachineType type) =>
      all.firstWhere((m) => m.type == type, orElse: () => all.first);
}

class UpgradeStatHelper {
  UpgradeStatHelper._();

  static const int maxLevel = 5;

  static int costForNextLevel(UpgradeCategory cat, int currentLevel) {
    final base = switch (cat) {
      UpgradeCategory.enginePower => 320,
      UpgradeCategory.hydraulicPower => 360,
      UpgradeCategory.trackTraction => 260,
      UpgradeCategory.attachmentStrength => 400,
      UpgradeCategory.fuelEfficiency => 280,
      UpgradeCategory.durability => 300,
      UpgradeCategory.operatingSpeed => 290,
      UpgradeCategory.stability => 270,
      UpgradeCategory.cargoCapacity => 310,
      UpgradeCategory.bucketCapacity => 290,
    };
    return (base * (1 + currentLevel * 0.65)).round();
  }

  static String label(UpgradeCategory cat) => switch (cat) {
    UpgradeCategory.enginePower => 'Engine Power',
    UpgradeCategory.hydraulicPower => 'Hydraulic Power',
    UpgradeCategory.trackTraction => 'Track Traction',
    UpgradeCategory.attachmentStrength => 'Attachment Strength',
    UpgradeCategory.fuelEfficiency => 'Fuel Efficiency',
    UpgradeCategory.durability => 'Durability',
    UpgradeCategory.operatingSpeed => 'Operating Speed',
    UpgradeCategory.stability => 'Stability',
    UpgradeCategory.cargoCapacity => 'Cargo Capacity',
    UpgradeCategory.bucketCapacity => 'Bucket Capacity',
  };

  /// Multiplies a machine stat by +14% per upgrade level.
  static double multiplier(int level) => 1.0 + level * 0.14;
}
