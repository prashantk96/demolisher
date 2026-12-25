import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/empire_controller.dart';
import '../core/theme.dart';
import '../models/world_model.dart';
import 'gameplay_screen.dart';

class WorldContractsScreen extends StatefulWidget {
  const WorldContractsScreen({super.key});

  @override
  State<WorldContractsScreen> createState() => _WorldContractsScreenState();
}

class _WorldContractsScreenState extends State<WorldContractsScreen> {
  String _selectedWorldId = WorldCatalog.worlds.first.id;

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
          // Left: 6 Worlds selector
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
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: sel ? EmpireColors.surfaceElevated : EmpireColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: sel ? EmpireColors.accent : EmpireColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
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
                          const SizedBox(height: 3),
                          Text(
                            unlocked ? w.subtitle : 'Requires ${w.requiredStars} stars',
                            style: const TextStyle(fontSize: 10, color: EmpireColors.textSecondary),
                            maxLines: 2,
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

          // Right: 18 missions for selected world
          Expanded(
            child: Obx(() {
              final worldUnlocked = c.progress.totalStars >= selectedWorld.requiredStars;
              return GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.55,
                ),
                itemCount: missions.length,
                itemBuilder: (_, i) {
                  final m = missions[i];
                  final stars = c.progress.missionStars[m.id] ?? 0;
                  return InkWell(
                    onTap: worldUnlocked
                        ? () => Get.to(() => GameplayScreen(mission: m))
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
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                '\$${m.contractValue}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: EmpireColors.success,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${m.typeLabel} • ${m.floors}F • ${m.destructionTargetPct}%',
                            style: const TextStyle(fontSize: 10, color: EmpireColors.textSecondary),
                          ),
                          const Spacer(),
                          Row(
                            children: List.generate(
                              3,
                              (si) => Icon(
                                Icons.star_rounded,
                                size: 15,
                                color: si < stars ? EmpireColors.accent : EmpireColors.border,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
