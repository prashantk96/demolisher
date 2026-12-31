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
    CareerStage(level: 1, title: 'Beginner Contractor',       minXp: 0,     incomeBonusPct: 0,   yardLabel: 'Dirt Lot & Starter Shed'),
    CareerStage(level: 2, title: 'Demolition Operator',       minXp: 400,   incomeBonusPct: 8,   yardLabel: 'Gravel Yard & Tool Rack'),
    CareerStage(level: 3, title: 'Professional Demolisher',   minXp: 1100,  incomeBonusPct: 16,  yardLabel: 'Paved Pad & Service Bay'),
    CareerStage(level: 4, title: 'Heavy Equipment Specialist',minXp: 2400,  incomeBonusPct: 26,  yardLabel: 'Dual Bay Heavy Garage'),
    CareerStage(level: 5, title: 'Industrial Contractor',     minXp: 4500,  incomeBonusPct: 38,  yardLabel: 'Reinforced Operations HQ'),
    CareerStage(level: 6, title: 'Demolition Tycoon',         minXp: 8000,  incomeBonusPct: 52,  yardLabel: 'Regional Fleet Depot'),
    CareerStage(level: 7, title: 'Demolition Empire',         minXp: 13500, incomeBonusPct: 70,  yardLabel: 'Flagship Empire Complex'),
  ];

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
