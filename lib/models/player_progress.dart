import '../core/constants.dart';
import 'machine_model.dart';
import 'material_type.dart';

/// Serializable local progression state persisted in Hive.
class PlayerProgress {
  PlayerProgress({
    this.cash = GameConstants.startingCash,
    this.tokens = GameConstants.startingTokens,
    this.recyclingFacilityLevel = 1,
    this.garageLevel = 1,
    this.selectedMachine = MachineType.excavator,
    this.selectedAttachment = ExcavatorAttachment.breaker,
    this.adsRemoved = false,
    this.loginStreak = 1,
    this.lastLoginIso = '',
    this.bestCollapseScore = 0,
    this.totalBlocksDestroyed = 0,
    this.totalContractsCompleted = 0,
    this.adTurboCharges = 0,
    this.xp = 0,
    this.blueprints = 0,
    this.upgradeParts = 0,
    this.bestCombo = 0,
    this.highScore = 0,
    this.selectedSkin = 'factory_amber',
    this.lastIncomeClaimIso = '',
    Set<String>? unlockedMachines,
    Map<String, int>? upgradeLevels,
    Map<String, int>? missionStars,
    Map<String, int>? recycledInventory,
    Set<String>? unlockedAchievements,
    Set<String>? unlockedSkins,
    Set<String>? claimedDailyIds,
    Set<String>? adUnlockedItems,
  }) : unlockedMachines = unlockedMachines ?? {MachineType.excavator.name, MachineType.miniExcavator.name},
       upgradeLevels = upgradeLevels ?? {},
       missionStars = missionStars ?? {},
       recycledInventory = recycledInventory ?? {},
       unlockedAchievements = unlockedAchievements ?? {},
       unlockedSkins = unlockedSkins ?? {'factory_amber'},
       claimedDailyIds = claimedDailyIds ?? {},
       adUnlockedItems = adUnlockedItems ?? {};

  int cash;
  int tokens;
  int recyclingFacilityLevel;
  int garageLevel;
  MachineType selectedMachine;
  ExcavatorAttachment selectedAttachment;
  bool adsRemoved;
  int loginStreak;
  String lastLoginIso;
  int bestCollapseScore;
  int totalBlocksDestroyed;
  int totalContractsCompleted;
  int adTurboCharges;
  int xp;
  int blueprints;
  int upgradeParts;
  int bestCombo;
  int highScore;
  String selectedSkin;
  String lastIncomeClaimIso;
  Set<String> unlockedMachines;
  Map<String, int> upgradeLevels; // key: "<machineName>.<categoryName>"
  Map<String, int> missionStars;  // key: missionId -> 1..3
  Map<String, int> recycledInventory; // key: MaterialType.name -> units
  Set<String> unlockedAchievements;
  Set<String> unlockedSkins;
  Set<String> claimedDailyIds;
  Set<String> adUnlockedItems; // permanent ad-only skins/perks

  int get totalStars => missionStars.values.fold(0, (a, b) => a + b);

  int upgradeLevel(MachineType machine, UpgradeCategory cat) =>
      upgradeLevels['${machine.name}.${cat.name}'] ?? 0;

  int totalUpgradeLevel(MachineType machine) {
    var sum = 0;
    for (final cat in UpgradeCategory.values) {
      sum += upgradeLevel(machine, cat);
    }
    return sum;
  }

  void setUpgradeLevel(MachineType machine, UpgradeCategory cat, int level) {
    upgradeLevels['${machine.name}.${cat.name}'] = level;
  }

  int materialUnits(MaterialType type) => recycledInventory[type.name] ?? 0;

  void addMaterialUnits(MaterialType type, int amount) {
    recycledInventory[type.name] = materialUnits(type) + amount;
  }

  bool isMachineUnlocked(MachineType type) => unlockedMachines.contains(type.name);

  Map<String, dynamic> toJson() => {
    'cash': cash,
    'tokens': tokens,
    'recyclingFacilityLevel': recyclingFacilityLevel,
    'garageLevel': garageLevel,
    'selectedMachine': selectedMachine.name,
    'selectedAttachment': selectedAttachment.name,
    'adsRemoved': adsRemoved,
    'loginStreak': loginStreak,
    'lastLoginIso': lastLoginIso,
    'bestCollapseScore': bestCollapseScore,
    'totalBlocksDestroyed': totalBlocksDestroyed,
    'totalContractsCompleted': totalContractsCompleted,
    'adTurboCharges': adTurboCharges,
    'xp': xp,
    'blueprints': blueprints,
    'upgradeParts': upgradeParts,
    'bestCombo': bestCombo,
    'highScore': highScore,
    'selectedSkin': selectedSkin,
    'lastIncomeClaimIso': lastIncomeClaimIso,
    'unlockedMachines': unlockedMachines.toList(),
    'upgradeLevels': upgradeLevels,
    'missionStars': missionStars,
    'recycledInventory': recycledInventory,
    'unlockedAchievements': unlockedAchievements.toList(),
    'unlockedSkins': unlockedSkins.toList(),
    'claimedDailyIds': claimedDailyIds.toList(),
    'adUnlockedItems': adUnlockedItems.toList(),
  };

  factory PlayerProgress.fromJson(Map<String, dynamic> json) {
    MachineType parseMachine(String? s) => MachineType.values.firstWhere(
      (e) => e.name == s,
      orElse: () => MachineType.excavator,
    );
    ExcavatorAttachment parseAtt(String? s) => ExcavatorAttachment.values.firstWhere(
      (e) => e.name == s,
      orElse: () => ExcavatorAttachment.breaker,
    );

    return PlayerProgress(
      cash: (json['cash'] as num?)?.toInt() ?? GameConstants.startingCash,
      tokens: (json['tokens'] as num?)?.toInt() ?? GameConstants.startingTokens,
      recyclingFacilityLevel: (json['recyclingFacilityLevel'] as num?)?.toInt() ?? 1,
      garageLevel: (json['garageLevel'] as num?)?.toInt() ?? 1,
      selectedMachine: parseMachine(json['selectedMachine'] as String?),
      selectedAttachment: parseAtt(json['selectedAttachment'] as String?),
      adsRemoved: json['adsRemoved'] as bool? ?? false,
      loginStreak: (json['loginStreak'] as num?)?.toInt() ?? 1,
      lastLoginIso: json['lastLoginIso'] as String? ?? '',
      bestCollapseScore: (json['bestCollapseScore'] as num?)?.toInt() ?? 0,
      totalBlocksDestroyed: (json['totalBlocksDestroyed'] as num?)?.toInt() ?? 0,
      totalContractsCompleted: (json['totalContractsCompleted'] as num?)?.toInt() ?? 0,
      adTurboCharges: (json['adTurboCharges'] as num?)?.toInt() ?? 0,
      xp: (json['xp'] as num?)?.toInt() ?? 0,
      blueprints: (json['blueprints'] as num?)?.toInt() ?? 0,
      upgradeParts: (json['upgradeParts'] as num?)?.toInt() ?? 0,
      bestCombo: (json['bestCombo'] as num?)?.toInt() ?? 0,
      highScore: (json['highScore'] as num?)?.toInt() ?? 0,
      selectedSkin: json['selectedSkin'] as String? ?? 'factory_amber',
      lastIncomeClaimIso: json['lastIncomeClaimIso'] as String? ?? '',
      unlockedMachines: Set<String>.from(
        (json['unlockedMachines'] as List?) ?? [MachineType.excavator.name],
      ),
      upgradeLevels: Map<String, int>.from(
        (json['upgradeLevels'] as Map?)?.map(
              (k, v) => MapEntry(k.toString(), (v as num).toInt()),
            ) ??
            {},
      ),
      missionStars: Map<String, int>.from(
        (json['missionStars'] as Map?)?.map(
              (k, v) => MapEntry(k.toString(), (v as num).toInt()),
            ) ??
            {},
      ),
      recycledInventory: Map<String, int>.from(
        (json['recycledInventory'] as Map?)?.map(
              (k, v) => MapEntry(k.toString(), (v as num).toInt()),
            ) ??
            {},
      ),
      unlockedAchievements: Set<String>.from(
        (json['unlockedAchievements'] as List?) ?? const [],
      ),
      unlockedSkins: Set<String>.from(
        (json['unlockedSkins'] as List?) ?? const ['factory_amber'],
      ),
      claimedDailyIds: Set<String>.from(
        (json['claimedDailyIds'] as List?) ?? const [],
      ),
      adUnlockedItems: Set<String>.from(
        (json['adUnlockedItems'] as List?) ?? const [],
      ),
    );
  }
}
