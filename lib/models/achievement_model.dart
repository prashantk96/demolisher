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
    AchievementDefinition(
      id: 'chain_master',
      title: 'Chain Reaction',
      description: 'Trigger a destruction combo of ×5 or higher.',
      rewardCash: 650,
      rewardTokens: 10,
    ),
    AchievementDefinition(
      id: 'demolition_pro',
      title: 'Rubble Baron',
      description: 'Destroy 250 structural components across contracts.',
      rewardCash: 1600,
      rewardTokens: 16,
    ),
    AchievementDefinition(
      id: 'star_collector',
      title: 'Precision Master',
      description: 'Earn 15 total contract stars across worlds.',
      rewardCash: 1400,
      rewardTokens: 15,
    ),
    AchievementDefinition(
      id: 'full_fleet',
      title: 'Heavy Division',
      description: 'Own 6 different heavy machines in your yard.',
      rewardCash: 2200,
      rewardTokens: 22,
    ),
    AchievementDefinition(
      id: 'score_legend',
      title: 'Demolition Legend',
      description: 'Reach a single-contract score of 5,000 points.',
      rewardCash: 2000,
      rewardTokens: 20,
    ),
  ];
}
