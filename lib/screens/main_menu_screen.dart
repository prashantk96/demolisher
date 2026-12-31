import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/empire_controller.dart';
import '../core/theme.dart';
import '../models/world_model.dart';
import '../widgets/engagement_loop_bar.dart';
import 'gameplay_screen.dart';
import 'garage_screen.dart';
import 'meta_screens.dart';
import 'recycling_screen.dart';
import 'world_contracts_screen.dart';

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<EmpireController>();
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Top resource bar
              Row(
                children: [
                  const Icon(Icons.construction_rounded, color: EmpireColors.accent, size: 28),
                  const SizedBox(width: 10),
                  const Text(
                    'DEMOLITION EMPIRE',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 1.4),
                  ),
                  const Spacer(),
                  Obx(() => _ResourceChip(
                    icon: Icons.attach_money_rounded,
                    value: '\$${c.progress.cash}',
                    color: EmpireColors.success,
                  )),
                  const SizedBox(width: 8),
                  Obx(() => _ResourceChip(
                    icon: Icons.toll_rounded,
                    value: '${c.progress.tokens}',
                    color: EmpireColors.info,
                  )),
                  const SizedBox(width: 8),
                  Obx(() => _ResourceChip(
                    icon: Icons.star_rounded,
                    value: '${c.progress.totalStars}',
                    color: EmpireColors.accent,
                  )),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => Get.to(() => const SettingsScreen()),
                    icon: const Icon(Icons.settings_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Career Rank & Equipment Yard Status Bar
              Obx(() {
                final lvl = c.playerLevel;
                final stage = c.careerStage;
                final pct = c.levelProgress;
                final nextXp = c.nextLevelXp;
                final nextMach = c.nextMilestoneMachine;
                final canClaim = c.canClaimYardIncome;
                final income = c.dailyYardIncome;
                return Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: EmpireColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: EmpireColors.accent.withValues(alpha: 0.35)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: EmpireColors.accent.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Text(
                              'LV.$lvl',
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: EmpireColors.accentBright),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      stage.title.toUpperCase(),
                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                                    ),
                                    const SizedBox(width: 8),
                                    if (nextMach != null)
                                      Flexible(
                                        child: Text(
                                          '• NEXT: ${nextMach.shortName} (Lv.${nextMach.unlockLevel} · \$${nextMach.unlockCost})',
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 10, color: EmpireColors.accentBright, fontWeight: FontWeight.w700),
                                        ),
                                      )
                                    else
                                      Flexible(
                                        child: Text(
                                          '• ${stage.yardLabel}',
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 10, color: EmpireColors.textSecondary),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: pct,
                                          minHeight: 5,
                                          backgroundColor: EmpireColors.surfaceElevated,
                                          color: EmpireColors.accent,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${c.progress.xp}/$nextXp XP',
                                      style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: EmpireColors.textSecondary),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          _ResourceChip(
                            icon: Icons.architecture_rounded,
                            value: '${c.progress.blueprints} BP',
                            color: EmpireColors.info,
                          ),
                          const SizedBox(width: 6),
                          _ResourceChip(
                            icon: Icons.build_rounded,
                            value: '${c.progress.upgradeParts}',
                            color: EmpireColors.accentBright,
                          ),
                          if (canClaim) ...[
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: () {
                                final paid = c.claimYardIncome();
                                if (paid > 0) {
                                  Get.snackbar(
                                    'Yard Income Collected',
                                    '+\$$paid business revenue from ${stage.yardLabel}!',
                                    snackPosition: SnackPosition.TOP,
                                    backgroundColor: const Color(0xEE1A202B),
                                    colorText: Colors.white,
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: EmpireColors.success,
                                foregroundColor: const Color(0xFF0A1410),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                minimumSize: const Size(0, 30),
                              ),
                              icon: const Icon(Icons.payments_rounded, size: 14),
                              label: Text('CLAIM +\$$income', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    const EngagementLoopBar(activeStep: 0),
                  ],
                );
              }),
              const SizedBox(height: 10),

              // Main Landscape Grid
              Expanded(
                child: Row(
                  children: [
                    // Hero Play Card (launches Phase 1 first contract or continues career)
                    Expanded(
                      flex: 5,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: EmpireColors.accent.withValues(alpha: 0.48)),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(17),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                'assets/renders/demolition_empire_hero.png',
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFF1A202B)),
                              ),
                              const DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [Color(0x550E1116), Color(0xDD0E1116)],
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Obx(() {
                                        final nextMission = c.missionRepo.allMissions.firstWhere(
                                          (m) => (c.progress.missionStars[m.id] ?? 0) == 0,
                                          orElse: () => c.missionRepo.allMissions.first,
                                        );
                                        final chapter = WorldCatalog.byId(nextMission.worldId).chapterTitle.toUpperCase();
                                        return Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: EmpireColors.accent.withValues(alpha: 0.22),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                '$chapter  •  NEXT CONTRACT',
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w800,
                                                  color: EmpireColors.accentBright,
                                                  letterSpacing: 0.8,
                                                ),
                                              ),
                                            ),
                                            const Spacer(),
                                            Text(
                                              nextMission.title.toUpperCase(),
                                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, height: 1.08),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              nextMission.storyWhy,
                                              style: const TextStyle(fontSize: 11.5, color: EmpireColors.textPrimary, height: 1.25),
                                              maxLines: 3,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 12),
                                            Row(
                                              children: [
                                                ElevatedButton.icon(
                                                  onPressed: () => Get.to(() => GameplayScreen(mission: nextMission)),
                                                  icon: const Icon(Icons.play_arrow_rounded),
                                                  label: const Text('DEPLOY CREW'),
                                                ),
                                                const SizedBox(width: 10),
                                                OutlinedButton.icon(
                                                  style: OutlinedButton.styleFrom(backgroundColor: const Color(0x880E1116)),
                                                  onPressed: () => Get.to(
                                                    () => GameplayScreen(mission: c.missionRepo.sandboxMission),
                                                  ),
                                                  icon: const Icon(Icons.science_outlined, size: 18),
                                                  label: const Text('SANDBOX'),
                                                ),
                                              ],
                                            ),
                                          ],
                                        );
                                      }),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Navigation Tiles
                    Expanded(
                      flex: 5,
                      child: GridView.count(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 1.9,
                        children: [
                          _MenuTile(
                            icon: Icons.public_rounded,
                            title: 'Career Map',
                            subtitle: '6 Worlds • 108 Missions',
                            onTap: () => Get.to(() => const WorldContractsScreen()),
                          ),
                          _MenuTile(
                            icon: Icons.precision_manufacturing_rounded,
                            title: 'Garage',
                            subtitle: '14 Machines & Upgrades',
                            onTap: () => Get.to(() => const GarageScreen()),
                          ),
                          _MenuTile(
                            icon: Icons.recycling_rounded,
                            title: 'Recycling',
                            subtitle: 'Sell & Upgrade Plant',
                            onTap: () => Get.to(() => const RecyclingScreen()),
                          ),
                          _MenuTile(
                            icon: Icons.emoji_events_rounded,
                            title: 'Challenges',
                            subtitle: 'Daily Rewards & Badges',
                            onTap: () => Get.to(() => const ChallengesAchievementsScreen()),
                          ),
                          _MenuTile(
                            icon: Icons.storefront_rounded,
                            title: 'Store',
                            subtitle: 'Packs & Ad Removal',
                            onTap: () => Get.to(() => const StoreScreen()),
                          ),
                          _MenuTile(
                            icon: Icons.tune_rounded,
                            title: 'Settings',
                            subtitle: 'Audio, Haptics, Quality',
                            onTap: () => Get.to(() => const SettingsScreen()),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResourceChip extends StatelessWidget {
  const _ResourceChip({required this.icon, required this.value, required this.color});
  final IconData icon;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: EmpireColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: EmpireColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 4),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: EmpireColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: EmpireColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: EmpireColors.accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: EmpireColors.accent, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 10, color: EmpireColors.textSecondary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
