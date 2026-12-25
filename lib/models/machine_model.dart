enum MachineType {
  excavator,
  wreckingCrane,
  bulldozer,
  wheelLoader,
  dumpTruck,
  miniExcavator,
  heavyExcavator,
  skidSteer,
  mobileCrusher,
  highReachExcavator,
  recyclingMachine,
  heavyTransportTruck,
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
    required this.fuelCapacity,
    required this.fuelBurnRate,
    required this.basePower,
    required this.baseSpeed,
    required this.baseDurability,
    required this.baseCargoCapacity,
    required this.isPlayableInArena,
    required this.strengths,
    required this.weaknesses,
  });

  final MachineType type;
  final String name;
  final String shortName;
  final String role;
  final int unlockCost;
  final double fuelCapacity;
  final double fuelBurnRate;
  final double basePower;
  final double baseSpeed;
  final double baseDurability;
  final int baseCargoCapacity;
  final bool isPlayableInArena;
  final String strengths;
  final String weaknesses;
}

class MachineCatalog {
  MachineCatalog._();

  static const List<MachineSpec> all = [
    MachineSpec(
      type: MachineType.excavator,
      name: 'CAT-120 Hydraulic Excavator',
      shortName: 'Excavator',
      role: 'Primary Demolition',
      unlockCost: 0,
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
      type: MachineType.wreckingCrane,
      name: 'IronSwinger 45T Crane',
      shortName: 'Wrecking Crane',
      role: 'Heavy Momentum Impacts',
      unlockCost: 2400,
      fuelCapacity: 120,
      fuelBurnRate: 1.9,
      basePower: 1.85,
      baseSpeed: 0.72,
      baseDurability: 130,
      baseCargoCapacity: 0,
      isPlayableInArena: true,
      strengths: 'Massive momentum-based ball impacts on tall walls',
      weaknesses: 'Slow travel, reduced stability on heavy swings',
    ),
    MachineSpec(
      type: MachineType.bulldozer,
      name: 'Dozer D8 Site Pusher',
      shortName: 'Bulldozer',
      role: 'Ground Clearing & Ramming',
      unlockCost: 1900,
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
      type: MachineType.wheelLoader,
      name: 'Loader WL-300',
      shortName: 'Wheel Loader',
      role: 'Debris Collection',
      unlockCost: 2800,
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
      unlockCost: 3400,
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
      type: MachineType.miniExcavator,
      name: 'Compact M-40 Excavator',
      shortName: 'Mini Excavator',
      role: 'Precision Interior Demo',
      unlockCost: 1400,
      fuelCapacity: 70,
      fuelBurnRate: 0.9,
      basePower: 0.85,
      baseSpeed: 1.3,
      baseDurability: 80,
      baseCargoCapacity: 0,
      isPlayableInArena: false,
      strengths: 'Tiny fuel burn, ideal for tight precision jobs',
      weaknesses: 'Weak against thick steel and slabs',
    ),
    MachineSpec(
      type: MachineType.heavyExcavator,
      name: 'Titan H-480 Excavator',
      shortName: 'Heavy Excavator',
      role: 'Industrial Demolition',
      unlockCost: 7500,
      fuelCapacity: 165,
      fuelBurnRate: 2.5,
      basePower: 2.2,
      baseSpeed: 0.9,
      baseDurability: 210,
      baseCargoCapacity: 0,
      isPlayableInArena: false,
      strengths: 'Crushes reinforced concrete effortlessly',
      weaknesses: 'High fuel and operating costs',
    ),
    MachineSpec(
      type: MachineType.skidSteer,
      name: 'BobCat S-65 Skid-Steer',
      shortName: 'Skid-Steer',
      role: 'Agile Cleanup',
      unlockCost: 2100,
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
      type: MachineType.mobileCrusher,
      name: 'CrushMax MC-900',
      shortName: 'Mobile Crusher',
      role: 'On-site Processing',
      unlockCost: 9800,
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
      type: MachineType.highReachExcavator,
      name: 'SkyReach HR-32',
      shortName: 'High-Reach',
      role: 'Multi-storey Towers',
      unlockCost: 12500,
      fuelCapacity: 190,
      fuelBurnRate: 3.1,
      basePower: 2.35,
      baseSpeed: 0.78,
      baseDurability: 195,
      baseCargoCapacity: 0,
      isPlayableInArena: false,
      strengths: 'Extreme boom height for skyscrapers',
      weaknesses: 'High tipping risk when fully extended',
    ),
    MachineSpec(
      type: MachineType.recyclingMachine,
      name: 'EcoSort Pro-500',
      shortName: 'Recycler',
      role: 'Material Recovery',
      unlockCost: 11200,
      fuelCapacity: 150,
      fuelBurnRate: 2.0,
      basePower: 1.3,
      baseSpeed: 0.65,
      baseDurability: 200,
      baseCargoCapacity: 60,
      isPlayableInArena: false,
      strengths: '+40% resale yield on recycled materials',
      weaknesses: 'Stationary processing unit',
    ),
    MachineSpec(
      type: MachineType.heavyTransportTruck,
      name: 'Goliath HT-60 Haul',
      shortName: 'Heavy Truck',
      role: 'Bulk Hauling',
      unlockCost: 8900,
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
  ];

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
