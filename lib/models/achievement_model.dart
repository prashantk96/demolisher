class AchievementDefinition {
  const AchievementDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.rewardCash,
    required this.rewardTokens,
  });

  final String id;
  final String title;
  final String description;
  final int rewardCash;
  final int rewardTokens;
}

class AchievementCatalog {
  AchievementCatalog._();

  static const List<AchievementDefinition> all = [
    AchievementDefinition(
      id: 'first_swing',
      title: 'First Swing',
      description: 'Complete your first demolition contract.',
      rewardCash: 300,
      rewardTokens: 5,
    ),
    AchievementDefinition(
      id: 'wrecking_crew',
      title: 'Wrecking Crew',
      description: 'Destroy 50 structural components across contracts.',
      rewardCash: 550,
      rewardTokens: 8,
    ),
    AchievementDefinition(
      id: 'heavy_iron',
      title: 'Heavy Iron',
      description: 'Own 3 different heavy machines in your garage.',
      rewardCash: 900,
      rewardTokens: 12,
    ),
    AchievementDefinition(
      id: 'green_demo',
      title: 'Eco Contractor',
      description: 'Upgrade your recycling facility to Level 2.',
      rewardCash: 600,
      rewardTokens: 10,
    ),
    AchievementDefinition(
      id: 'empire_builder',
      title: 'Empire Builder',
      description: 'Complete 25 contracts with at least 1 star.',
      rewardCash: 2500,
      rewardTokens: 25,
    ),
  ];
}
