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
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today_rounded, color: EmpireColors.accent),
                title: Text('Daily Login Reward (Day ${c.progress.loginStreak}/7)', style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: const Text('Free offline bonus cash & tokens every day'),
                trailing: ElevatedButton(
                  onPressed: claimed ? null : c.claimDailyLoginReward,
                  child: Text(claimed ? 'CLAIMED' : 'CLAIM'),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text('ACHIEVEMENTS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: EmpireColors.accent)),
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
                    '+\$${a.rewardCash}  +${a.rewardTokens}T',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: EmpireColors.success),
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
