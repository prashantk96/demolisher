import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../configuration/iap_config.dart';
import '../controllers/empire_controller.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import '../models/achievement_model.dart';

class ChallengesAchievementsScreen extends StatelessWidget {
  const ChallengesAchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<EmpireController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Daily Challenges & Achievements', style: TextStyle(fontWeight: FontWeight.w800))),
      body: Obx(() {
        final today = DateTime.now().toIso8601String().substring(0, 10);
        final claimed = c.progress.lastLoginIso == today;
        final challenges = c.dailyChallenges;
        final stage = c.careerStage;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today_rounded, color: EmpireColors.accent),
                title: Text('Daily Login Reward (Day ${c.progress.loginStreak}/7)', style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: const Text('Free offline bonus cash, tokens & +80 XP every day'),
                trailing: ElevatedButton(
                  onPressed: claimed ? null : c.claimDailyLoginReward,
                  child: Text(claimed ? 'CLAIMED' : 'CLAIM'),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text('PERSONAL RECORDS & STATS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: EmpireColors.accent)),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _RecordChip(label: 'RANK', value: 'Lv.${stage.level} ${stage.title}', color: EmpireColors.accentBright),
                    _RecordChip(label: 'HIGH SCORE', value: '${c.progress.highScore}', color: EmpireColors.accent),
                    _RecordChip(label: 'MAX CHAIN', value: '×${c.progress.bestCombo}', color: const Color(0xFFFB7185)),
                    _RecordChip(label: 'BEST COLLAPSE', value: '${c.progress.bestCollapseScore}%', color: EmpireColors.success),
                    _RecordChip(label: 'BLOCKS BROKEN', value: '${c.progress.totalBlocksDestroyed}', color: EmpireColors.info),
                    _RecordChip(label: 'BLUEPRINTS', value: '${c.progress.blueprints}', color: EmpireColors.info),
                    _RecordChip(label: 'UPGRADE PARTS', value: '${c.progress.upgradeParts}', color: EmpireColors.accentBright),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text('DAILY OPTIONAL CHALLENGES', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: EmpireColors.accent)),
            const SizedBox(height: 8),
            ...challenges.map((ch) {
              final chClaimed = c.progress.claimedDailyIds.contains(ch.id);
              final ratio = ch.target > 0 ? (ch.current / ch.target).clamp(0.0, 1.0) : 0.0;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(
                        chClaimed
                            ? Icons.check_circle_rounded
                            : (ch.isComplete ? Icons.stars_rounded : Icons.flag_rounded),
                        color: chClaimed
                            ? EmpireColors.success
                            : (ch.isComplete ? EmpireColors.accentBright : EmpireColors.textMuted),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(ch.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                            const SizedBox(height: 2),
                            Text(ch.description, style: const TextStyle(fontSize: 11.5, color: EmpireColors.textSecondary)),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: ratio,
                                      minHeight: 5,
                                      backgroundColor: EmpireColors.surfaceElevated,
                                      color: ch.isComplete ? EmpireColors.success : EmpireColors.accent,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text('${ch.current}/${ch.target}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '+\$${ch.rewardCash}  +${ch.rewardTokens}T  +${ch.rewardXp} XP',
                              style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: EmpireColors.success),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: (ch.isComplete && !chClaimed)
                            ? () {
                                if (c.claimDailyChallenge(ch)) {
                                  Get.snackbar(
                                    'Challenge Complete!',
                                    'Earned \$${ch.rewardCash}, +${ch.rewardTokens}T & +${ch.rewardXp} XP',
                                    snackPosition: SnackPosition.TOP,
                                  );
                                }
                              }
                            : null,
                        child: Text(chClaimed ? 'DONE' : 'CLAIM', style: const TextStyle(fontSize: 11)),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 14),
            Text(
              'ACHIEVEMENTS (${c.progress.unlockedAchievements.length}/${AchievementCatalog.all.length})',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: EmpireColors.accent),
            ),
            const SizedBox(height: 8),
            ...AchievementCatalog.all.map((a) {
              final done = c.progress.unlockedAchievements.contains(a.id);
              return Card(
                child: ListTile(
                  leading: Icon(
                    done ? Icons.emoji_events_rounded : Icons.lock_outline_rounded,
                    color: done ? EmpireColors.accent : EmpireColors.textMuted,
                  ),
                  title: Text(a.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(a.description, style: const TextStyle(fontSize: 12)),
                  trailing: Text(
                    done ? 'UNLOCKED' : '+\$${a.rewardCash}  +${a.rewardTokens}T',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: done ? EmpireColors.accentBright : EmpireColors.success,
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      }),
    );
  }
}

class _RecordChip extends StatelessWidget {
  const _RecordChip({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: EmpireColors.surfaceElevated,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label: ', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: EmpireColors.textSecondary)),
          Text(value, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: color)),
        ],
      ),
    );
  }
}

class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<EmpireController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Premium Store (IAP)', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          TextButton(
            onPressed: c.iap.restore,
            child: const Text('RESTORE'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Text(
              'Optional purchases only. Entire main progression is achievable offline without spending real money. Server-side receipt verification must be connected before production rewards are granted.',
              style: TextStyle(fontSize: 11, color: EmpireColors.textSecondary),
            ),
          ),
          ...IapConfig.products.map((p) => Card(
            child: ListTile(
              leading: const Icon(Icons.shopping_bag_rounded, color: EmpireColors.accent),
              title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(p.description, style: const TextStyle(fontSize: 12)),
              trailing: ElevatedButton(
                onPressed: () async {
                  final ok = await c.iap.buy(p);
                  if (!ok) {
                    Get.snackbar('Store Unavailable', 'Configure store SKUs & receipt verifier before billing.');
                  }
                },
                child: Text(p.fallbackPrice),
              ),
            ),
          )),
        ],
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<EmpireController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.w800))),
      body: Obx(() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Sound Effects', style: TextStyle(fontWeight: FontWeight.w700)),
            value: c.soundEnabled.value,
            onChanged: c.toggleSound,
          ),
          SwitchListTile(
            title: const Text('Haptic Feedback', style: TextStyle(fontWeight: FontWeight.w700)),
            value: c.hapticsEnabled.value,
            onChanged: c.toggleHaptics,
          ),
          ListTile(
            title: const Text('Control Sensitivity', style: TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Slider(
              min: 0.5,
              max: 1.8,
              divisions: 13,
              value: c.controlSensitivity.value,
              onChanged: c.setSensitivity,
            ),
            trailing: Text('${(c.controlSensitivity.value * 100).round()}%'),
          ),
          ListTile(
            title: const Text('Camera Shake Intensity', style: TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Slider(
              min: 0.0,
              max: 1.5,
              divisions: 15,
              value: c.shakeIntensity.value,
              onChanged: c.setShakeIntensity,
            ),
            trailing: Text('${(c.shakeIntensity.value * 100).round()}%'),
          ),
          ListTile(
            title: const Text('Frame Rate Target', style: TextStyle(fontWeight: FontWeight.w700)),
            subtitle: const Text('Use 30 FPS to conserve battery on older devices', style: TextStyle(fontSize: 11)),
            trailing: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 30, label: Text('30 FPS')),
                ButtonSegment(value: 60, label: Text('60 FPS')),
              ],
              selected: {c.targetFps.value},
              onSelectionChanged: (s) => c.setTargetFps(s.first),
            ),
          ),
          ListTile(
            title: const Text('Graphics Preset', style: TextStyle(fontWeight: FontWeight.w700)),
            trailing: SegmentedButton<GraphicsQuality>(
              segments: const [
                ButtonSegment(value: GraphicsQuality.low, label: Text('Low')),
                ButtonSegment(value: GraphicsQuality.medium, label: Text('Med')),
                ButtonSegment(value: GraphicsQuality.high, label: Text('High')),
              ],
              selected: {c.graphicsQuality.value},
              onSelectionChanged: (s) => c.setGraphicsQuality(s.first),
            ),
          ),
        ],
      )),
    );
  }
}
