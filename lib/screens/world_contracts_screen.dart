import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/empire_controller.dart';
import '../core/theme.dart';
import '../models/material_type.dart' as gm;
import '../models/mission_model.dart';
import '../models/world_model.dart';
import 'gameplay_screen.dart';

class WorldContractsScreen extends StatefulWidget {
  const WorldContractsScreen({super.key});

  @override
  State<WorldContractsScreen> createState() => _WorldContractsScreenState();
}

class _WorldContractsScreenState extends State<WorldContractsScreen> {
  String _selectedWorldId = WorldCatalog.worlds.first.id;

  void _showContractBriefing(BuildContext context, MissionDefinition m, WorldDefinition w, int stars) {
    final toolLabel = switch (m.recommendedTool) {
      'jcb' => 'JCB Excavator (Free)',
      'ball' => 'Wrecking Crane (Free)',
      'breaker' => 'Hydraulic Breaker (Free)',
      'c4' => 'C4 Charges (Ad)',
      'dozer' => 'Bulldozer (Ad/Owned)',
      _ => 'Demolition Cannon (Ad)',
    };
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: EmpireColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: EmpireColors.accent, width: 1.2),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680, maxHeight: 360),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: EmpireColors.accent.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${w.chapterTitle.toUpperCase()}  •  ${m.typeLabel.toUpperCase()}',
                        style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, color: EmpireColors.accentBright, letterSpacing: 0.7),
                      ),
                    ),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '\$${m.contractValue} base  •  +\$${m.bonusReward} (+50% Perfect)',
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: EmpireColors.success),
                        ),
                        Text(
                          (m.type == MissionType.precisionDemolition ||
                                  m.type == MissionType.protectNeighbor ||
                                  m.type == MissionType.selectiveWall)
                              ? '+25% Precision  •  +10–30% Recycling'
                              : '+10–30% Recycling  •  XP & Blueprints',
                          style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: EmpireColors.accentBright),
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${m.title} — Client: ${m.clientName}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),

                // 3-Column Briefing: WHAT / WHY / HOW
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _BriefingCard(
                          icon: Icons.apartment_rounded,
                          label: 'WHAT WE DEMOLISH',
                          accent: EmpireColors.info,
                          body: m.targetWhat,
                          footer: 'Target: ${m.destructionTargetPct}% • ${m.floors}F ${gm.MaterialCatalog.of(m.primaryMaterial).label}',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _BriefingCard(
                          icon: Icons.campaign_rounded,
                          label: 'WHY IT MATTERS',
                          accent: EmpireColors.accent,
                          body: m.storyWhy,
                          footer: m.optionalObjective,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 12,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: EmpireColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: EmpireColors.success.withValues(alpha: 0.4)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.engineering_rounded, size: 14, color: EmpireColors.success),
                                  const SizedBox(width: 5),
                                  const Text(
                                    'HOW WE DO IT',
                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: EmpireColors.success, letterSpacing: 0.7),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Lead tool: $toolLabel',
                                style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: EmpireColors.accentBright),
                              ),
                              const SizedBox(height: 4),
                              Expanded(
                                child: SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      for (var idx = 0; idx < m.tacticalSteps.length; idx++)
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 3),
                                          child: Text(
                                            '${idx + 1}. ${m.tacticalSteps[idx]}',
                                            style: const TextStyle(fontSize: 10, color: EmpireColors.textPrimary, height: 1.25),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Foreman Quote + Deploy Actions
                Row(
                  children: [
                    const Icon(Icons.headset_mic_rounded, size: 16, color: EmpireColors.accent),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        m.foremanCallout,
                        style: const TextStyle(fontSize: 10.5, fontStyle: FontStyle.italic, color: EmpireColors.textSecondary),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        Get.to(() => GameplayScreen(mission: m, startIn2D: true));
                      },
                      child: const Text('2D MODE', style: TextStyle(fontSize: 11)),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        Get.to(() => GameplayScreen(mission: m));
                      },
                      icon: const Icon(Icons.play_arrow_rounded, size: 18),
                      label: Text(stars > 0 ? 'REPLAY CONTRACT' : 'ACCEPT & DEPLOY', style: const TextStyle(fontSize: 11)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Get.find<EmpireController>();
    final missions = c.missionRepo.byWorld(_selectedWorldId);
    final selectedWorld = WorldCatalog.byId(_selectedWorldId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Career Mode — Worlds & Contracts', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Obx(() => Text(
                '★ ${c.progress.totalStars}   \$${c.progress.cash}',
                style: const TextStyle(fontWeight: FontWeight.w800, color: EmpireColors.accent),
              )),
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          // Left: 6 Worlds selector with chapter titles
          SizedBox(
            width: 245,
            child: ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: WorldCatalog.worlds.length,
              itemBuilder: (_, i) {
                final w = WorldCatalog.worlds[i];
                final unlocked = c.progress.totalStars >= w.requiredStars;
                final sel = w.id == _selectedWorldId;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () => setState(() => _selectedWorldId = w.id),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: sel ? EmpireColors.surfaceElevated : EmpireColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: sel ? EmpireColors.accent : EmpireColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            w.chapterTitle.toUpperCase(),
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.6,
                              color: sel ? EmpireColors.accentBright : EmpireColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  w.name,
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                                ),
                              ),
                              Icon(
                                unlocked ? Icons.check_circle_outline : Icons.lock_outline,
                                size: 16,
                                color: unlocked ? EmpireColors.success : EmpireColors.textMuted,
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            unlocked ? w.clientOrg : 'Requires ${w.requiredStars} stars',
                            style: const TextStyle(fontSize: 10, color: EmpireColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const VerticalDivider(width: 1, color: EmpireColors.border),

          // Right: World story header + 18 mission cards
          Expanded(
            child: Obx(() {
              final worldUnlocked = c.progress.totalStars >= selectedWorld.requiredStars;
              return Column(
                children: [
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: EmpireColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: EmpireColors.accent.withValues(alpha: 0.35)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.menu_book_rounded, size: 18, color: EmpireColors.accent),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${selectedWorld.chapterTitle}  •  Client: ${selectedWorld.clientOrg}',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: EmpireColors.accentBright),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                selectedWorld.chapterStory,
                                style: const TextStyle(fontSize: 10.5, color: EmpireColors.textSecondary, height: 1.25),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.all(12),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 1.48,
                      ),
                      itemCount: missions.length,
                      itemBuilder: (_, i) {
                        final m = missions[i];
                        final stars = c.progress.missionStars[m.id] ?? 0;
                        return InkWell(
                          onTap: worldUnlocked
                              ? () => _showContractBriefing(context, m, selectedWorld, stars)
                              : null,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: EmpireColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: stars > 0 ? EmpireColors.success.withValues(alpha: 0.5) : EmpireColors.border,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        m.title,
                                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11.5),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      '\$${m.contractValue}',
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: EmpireColors.success,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${m.typeLabel} • ${m.floors}F • ${m.destructionTargetPct}%',
                                  style: const TextStyle(fontSize: 9.5, color: EmpireColors.accentBright, fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 3),
                                Expanded(
                                  child: Text(
                                    m.storyWhy,
                                    style: const TextStyle(fontSize: 9.5, color: EmpireColors.textSecondary, height: 1.2),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Row(
                                  children: [
                                    ...List.generate(
                                      3,
                                      (si) => Icon(
                                        Icons.star_rounded,
                                        size: 14,
                                        color: si < stars ? EmpireColors.accent : EmpireColors.border,
                                      ),
                                    ),
                                    const Spacer(),
                                    const Text(
                                      'BRIEFING ›',
                                      style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: EmpireColors.accent),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _BriefingCard extends StatelessWidget {
  const _BriefingCard({
    required this.icon,
    required this.label,
    required this.accent,
    required this.body,
    required this.footer,
  });

  final IconData icon;
  final String label;
  final Color accent;
  final String body;
  final String footer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: EmpireColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: accent),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: accent, letterSpacing: 0.6),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                body,
                style: const TextStyle(fontSize: 10.5, color: EmpireColors.textPrimary, height: 1.3),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            footer,
            style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: EmpireColors.textSecondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
