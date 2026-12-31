/// 7-stage Demolition Empire career progression, paint skins, and daily
/// optional challenges (all computed deterministically for offline play).
class CareerStage {
  const CareerStage({
    required this.level,
    required this.title,
    required this.minXp,
    required this.incomeBonusPct,
    required this.yardLabel,
  });

  final int level;
  final String title;
  final int minXp;
  final int incomeBonusPct;
  final String yardLabel;
}

class CareerCatalog {
  CareerCatalog._();

  static const List<CareerStage> stages = [
    CareerStage(level: 1,  title: 'Beginner Contractor',        minXp: 0,      incomeBonusPct: 0,  yardLabel: 'Dirt Lot & Starter Shed'),
    CareerStage(level: 5,  title: 'Demolition Operator',        minXp: 1800,   incomeBonusPct: 10, yardLabel: 'Gravel Yard & Tool Rack'),
    CareerStage(level: 12, title: 'Professional Demolisher',    minXp: 10725,  incomeBonusPct: 20, yardLabel: 'Paved Pad & Service Bay'),
    CareerStage(level: 20, title: 'Heavy Equipment Specialist', minXp: 29925,  incomeBonusPct: 32, yardLabel: 'Dual Bay Heavy Garage'),
    CareerStage(level: 30, title: 'Industrial Contractor',      minXp: 67425,  incomeBonusPct: 45, yardLabel: 'Reinforced Operations HQ'),
    CareerStage(level: 40, title: 'Demolition Tycoon',          minXp: 119925, incomeBonusPct: 58, yardLabel: 'Regional Fleet Depot'),
    CareerStage(level: 50, title: 'Demolition Empire',          minXp: 187425, incomeBonusPct: 75, yardLabel: 'Flagship Empire Complex'),
  ];

  static const Set<int> unlockMilestoneLevels = {5, 12, 20, 35, 50};

  /// Smooth cumulative XP required to reach [level] (Lv.1 = 0, Lv.5 = 1,800,
  /// Lv.12 = 10,725, Lv.20 = 29,925, Lv.35 = 91,800, Lv.50 = 187,425).
  static int totalXpForLevel(int level) {
    if (level <= 1) return 0;
    return 75 * (level - 1) * (level + 1);
  }

  /// Current player level (1..50+) for cumulative [xp].
  static int playerLevelForXp(int xp) {
    if (xp <= 0) return 1;
    var lvl = 1;
    while (lvl < 99 && xp >= totalXpForLevel(lvl + 1)) {
      lvl++;
    }
    return lvl;
  }

  /// Progress fraction (0..1) inside the current player level toward the next.
  static double levelProgressForXp(int xp) {
    final lvl = playerLevelForXp(xp);
    final cur = totalXpForLevel(lvl);
    final nxt = totalXpForLevel(lvl + 1);
    final span = nxt - cur;
    if (span <= 0) return 1.0;
    return ((xp - cur) / span).clamp(0.0, 1.0);
  }

  /// Blueprints granted when advancing from [prevLevel] to [newLevel].
  /// Major machine-unlock milestones award 2 blueprints; every other 5th level awards 1.
  static int milestoneBlueprintsBetween(int prevLevel, int newLevel) {
    if (newLevel <= prevLevel) return 0;
    var bp = 0;
    for (var l = prevLevel + 1; l <= newLevel; l++) {
      if (unlockMilestoneLevels.contains(l)) {
        bp += 2;
      } else if (l % 5 == 0) {
        bp += 1;
      }
    }
    return bp;
  }

  static CareerStage stageForXp(int xp) {
    CareerStage current = stages.first;
    for (final s in stages) {
      if (xp >= s.minXp) current = s;
    }
    return current;
  }

  static CareerStage? nextStageForXp(int xp) {
    for (final s in stages) {
      if (xp < s.minXp) return s;
    }
    return null;
  }

  static double progressToNext(int xp) {
    final cur = stageForXp(xp);
    final nxt = nextStageForXp(xp);
    if (nxt == null) return 1.0;
    final span = nxt.minXp - cur.minXp;
    if (span <= 0) return 1.0;
    return ((xp - cur.minXp) / span).clamp(0.0, 1.0);
  }
}

class MachineSkin {
  const MachineSkin({
    required this.id,
    required this.name,
    required this.tokenCost,
    required this.rgb,
    required this.hexColor,
    required this.metalBoost,
    required this.description,
  });

  final String id;
  final String name;
  final int tokenCost;
  final List<double> rgb; // Normalized [r, g, b] tint pushed to 3D engine
  final int hexColor;
  final double metalBoost;
  final String description;
}

class MachineSkinCatalog {
  MachineSkinCatalog._();

  static const List<MachineSkin> all = [
    MachineSkin(
      id: 'factory_amber',
      name: 'Factory Amber',
      tokenCost: 0,
      rgb: [0.96, 0.70, 0.12],
      hexColor: 0xFFF5B21F,
      metalBoost: 0.0,
      description: 'Classic heavy-construction yellow enamel.',
    ),
    MachineSkin(
      id: 'stealth_black',
      name: 'Stealth Graphite',
      tokenCost: 18,
      rgb: [0.28, 0.31, 0.36],
      hexColor: 0xFF474F5C,
      metalBoost: 0.22,
      description: 'Matte tactical charcoal armor finish.',
    ),
    MachineSkin(
      id: 'brushed_titanium',
      name: 'Brushed Titanium',
      tokenCost: 22,
      rgb: [0.76, 0.80, 0.86],
      hexColor: 0xFFC2CCDB,
      metalBoost: 0.38,
      description: 'Raw industrial alloy sheen.',
    ),
    MachineSkin(
      id: 'crimson_works',
      name: 'Crimson Works',
      tokenCost: 15,
      rgb: [0.84, 0.22, 0.18],
      hexColor: 0xFFD6382E,
      metalBoost: 0.08,
      description: 'High-visibility demolition red livery.',
    ),
    MachineSkin(
      id: 'safety_cobalt',
      name: 'Safety Cobalt',
      tokenCost: 15,
      rgb: [0.20, 0.50, 0.86],
      hexColor: 0xFF3380DB,
      metalBoost: 0.10,
      description: 'Deep steel-blue contractor fleet paint.',
    ),
    MachineSkin(
      id: 'gold_chrome',
      name: 'Prestige Gold',
      tokenCost: 40,
      rgb: [0.98, 0.78, 0.22],
      hexColor: 0xFFFAC738,
      metalBoost: 0.48,
      description: 'Mirror-gold demolition legend finish.',
    ),
  ];

  static MachineSkin byId(String id) =>
      all.firstWhere((s) => s.id == id, orElse: () => all.first);
}

class DailyChallengeDef {
  const DailyChallengeDef({
    required this.id,
    required this.title,
    required this.description,
    required this.rewardCash,
    required this.rewardTokens,
    required this.rewardXp,
    required this.target,
    required this.current,
  });

  final String id;
  final String title;
  final String description;
  final int rewardCash;
  final int rewardTokens;
  final int rewardXp;
  final int target;
  final int current;

  bool get isComplete => current >= target;
}
