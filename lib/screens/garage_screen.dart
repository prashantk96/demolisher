import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/empire_controller.dart';
import '../core/theme.dart';
import '../models/career_model.dart';
import '../models/machine_model.dart';
import '../widgets/engagement_loop_bar.dart';

class GarageScreen extends StatefulWidget {
  const GarageScreen({super.key});

  @override
  State<GarageScreen> createState() => _GarageScreenState();
}

class _GarageScreenState extends State<GarageScreen> {
  MachineType _inspected = MachineType.excavator;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<EmpireController>();
    final spec = MachineCatalog.byType(_inspected);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Machinery Garage & Dealership', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Obx(() => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${c.progress.blueprints} BP', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: EmpireColors.info)),
                  const SizedBox(width: 10),
                  Text('${c.progress.upgradeParts} PTS', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: EmpireColors.accentBright)),
                  const SizedBox(width: 10),
                  Text('${c.progress.tokens} T', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: EmpireColors.info)),
                  const SizedBox(width: 10),
                  Text(
                    '\$${c.progress.cash}',
                    style: const TextStyle(fontWeight: FontWeight.w900, color: EmpireColors.success),
                  ),
                ],
              )),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: EngagementLoopBar(activeStep: 3, compact: true),
          ),
          Expanded(
            child: Row(
        children: [
          // Left list: 14 heavy machines (6 core Lv.1-50 milestones + supporting fleet)
          SizedBox(
            width: 268,
            child: Obx(() {
              final p = c.progress;
              final curLvl = c.playerLevel;
              return ListView.builder(
                padding: const EdgeInsets.all(10),
                itemCount: MachineCatalog.all.length,
                itemBuilder: (_, i) {
                  final m = MachineCatalog.all[i];
                  final owned = p.isMachineUnlocked(m.type);
                  final active = p.selectedMachine == m.type;
                  final sel = m.type == _inspected;
                  final lvlLocked = !owned && curLvl < m.unlockLevel;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: InkWell(
                      onTap: () => setState(() => _inspected = m.type),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: sel ? EmpireColors.surfaceElevated : EmpireColors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: sel
                                ? EmpireColors.accent
                                : (m.isCoreMilestone ? EmpireColors.accent.withValues(alpha: 0.35) : EmpireColors.border),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      if (m.isCoreMilestone)
                                        Container(
                                          margin: const EdgeInsets.only(right: 5),
                                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                          decoration: BoxDecoration(
                                            color: EmpireColors.accent.withValues(alpha: 0.22),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            'LV.${m.unlockLevel}',
                                            style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900, color: EmpireColors.accentBright),
                                          ),
                                        ),
                                      Flexible(
                                        child: Text(
                                          m.shortName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(m.role, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: EmpireColors.textSecondary)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 4),
                            if (active)
                              const Text('ACTIVE', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, color: EmpireColors.accent))
                            else if (owned)
                              const Text('OWNED', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: EmpireColors.success))
                            else if (lvlLocked)
                              Text('LV.${m.unlockLevel}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: EmpireColors.textMuted))
                            else if (m.unlockCost == 0)
                              const Text('FREE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: EmpireColors.success))
                            else
                              Text('\$${m.unlockCost}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: EmpireColors.textSecondary)),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
          const VerticalDivider(width: 1, color: EmpireColors.border),

          // Right detail & upgrades
          Expanded(
            child: Obx(() {
              final owned = c.progress.isMachineUnlocked(_inspected);
              final lvlOk = c.playerLevel >= spec.unlockLevel;
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 118,
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF1E2530), Color(0xFF12161D)],
                        ),
                        border: Border.all(color: EmpireColors.border),
                      ),
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: Image.asset(
                              'assets/images/blender/excavator_hero_sprite.png',
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => const Icon(Icons.construction_rounded, size: 54, color: EmpireColors.accent),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(spec.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: EmpireColors.accent.withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: Text(
                                        'TIER LV.${c.progress.totalUpgradeLevel(_inspected)}',
                                        style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, color: EmpireColors.accentBright),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Unlocks Lv.${spec.unlockLevel} · ${spec.unlockCost == 0 ? 'FREE' : '\$${spec.unlockCost}'}',
                                      style: const TextStyle(fontSize: 9.5, color: EmpireColors.textSecondary, fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text('${spec.strengths}  •  Weakness: ${spec.weaknesses}', style: const TextStyle(fontSize: 11, color: EmpireColors.textSecondary)),
                                if (!spec.isPlayableInArena)
                                  const Padding(
                                    padding: EdgeInsets.only(top: 3),
                                    child: Text(
                                      'Fleet progression unit — upgrades apply to company stats.',
                                      style: TextStyle(fontSize: 10, color: EmpireColors.accent),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: !owned
                                ? ElevatedButton(
                                    onPressed: c.canBuyMachine(_inspected)
                                        ? () => c.buyMachine(_inspected)
                                        : null,
                                    child: Text(
                                      !lvlOk
                                          ? 'LV.${spec.unlockLevel} REQ'
                                          : (spec.unlockCost == 0 ? 'CLAIM FREE' : 'BUY \$${spec.unlockCost}'),
                                    ),
                                  )
                                : (c.progress.selectedMachine != _inspected && spec.isPlayableInArena)
                                    ? ElevatedButton(
                                        onPressed: () => c.selectMachine(_inspected),
                                        child: const Text('EQUIP'),
                                      )
                                    : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    const Text('FLEET PAINT SKINS  •  APPLIES LIVE IN 3D', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: EmpireColors.accent)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: MachineSkinCatalog.all.map((skin) {
                        final unlocked = c.progress.unlockedSkins.contains(skin.id);
                        final active = c.progress.selectedSkin == skin.id;
                        return InkWell(
                          onTap: () {
                            if (unlocked) {
                              c.selectSkin(skin.id);
                            } else if (c.buySkinWithTokens(skin.id)) {
                              Get.snackbar('Paint Unlocked!', '${skin.name} equipped on your fleet.', snackPosition: SnackPosition.TOP);
                            } else {
                              Get.snackbar('Not Enough Tokens', 'Need ${skin.tokenCost}T to unlock ${skin.name}.', snackPosition: SnackPosition.TOP);
                            }
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            width: 158,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: active ? EmpireColors.surfaceElevated : EmpireColors.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: active ? EmpireColors.accent : EmpireColors.border,
                                width: active ? 1.6 : 1.0,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: Color(skin.hexColor),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white54, width: 1.2),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(skin.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800)),
                                      Text(
                                        active ? 'ACTIVE' : (unlocked ? 'EQUIP' : '${skin.tokenCost} T'),
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w900,
                                          color: active
                                              ? EmpireColors.accentBright
                                              : (unlocked ? EmpireColors.success : EmpireColors.info),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    if (_inspected == MachineType.excavator) ...[
                      const Text('EXCAVATOR ATTACHMENT', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: EmpireColors.accent)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: ExcavatorAttachment.values.map((att) {
                          final sel = c.progress.selectedAttachment == att;
                          return ChoiceChip(
                            label: Text(att.name.toUpperCase()),
                            selected: sel,
                            selectedColor: EmpireColors.accent,
                            onSelected: (_) => c.selectAttachment(att),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                    ],

                    const Text('AD-EXCLUSIVE GEAR  •  NOT SOLD FOR CASH', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: EmpireColors.accentBright)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        _AdExclusiveCard(
                          icon: Icons.bolt_rounded,
                          title: 'Turbo Hydraulics',
                          subtitle: '+25% power next contract (${c.progress.adTurboCharges} ready)',
                          unlocked: false,
                          buttonLabel: 'WATCH AD',
                          onWatch: () async {
                            final ok = await c.ads.showRewarded(onRewardEarned: c.grantAdTurboCharge);
                            if (!ok) Get.snackbar('Ad Unavailable', 'Try again when a rewarded ad is ready.');
                          },
                        ),
                        _AdExclusiveCard(
                          icon: Icons.hardware_rounded,
                          title: 'Nitro Breaker Tip',
                          subtitle: 'Permanent +12% demolition force',
                          unlocked: c.progress.adUnlockedItems.contains('nitro_breaker_tip'),
                          buttonLabel: 'AD UNLOCK',
                          onWatch: () async {
                            final ok = await c.ads.showRewarded(
                              onRewardEarned: () => c.grantAdExclusiveItem('nitro_breaker_tip'),
                            );
                            if (!ok) Get.snackbar('Ad Unavailable', 'Try again when a rewarded ad is ready.');
                          },
                        ),
                        _AdExclusiveCard(
                          icon: Icons.workspace_premium_rounded,
                          title: 'Gold Chrome Skin',
                          subtitle: 'Prestige ad-only fleet finish',
                          unlocked: c.progress.adUnlockedItems.contains('gold_chrome_skin'),
                          buttonLabel: 'AD UNLOCK',
                          onWatch: () async {
                            final ok = await c.ads.showRewarded(
                              onRewardEarned: () => c.grantAdExclusiveItem('gold_chrome_skin'),
                            );
                            if (!ok) Get.snackbar('Ad Unavailable', 'Try again when a rewarded ad is ready.');
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    const Text('COMPONENT UPGRADES', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: EmpireColors.accent)),
                    const SizedBox(height: 8),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 3.1,
                      children: UpgradeCategory.values.map((cat) {
                        final lvl = c.progress.upgradeLevel(_inspected, cat);
                        final maxed = lvl >= UpgradeStatHelper.maxLevel;
                        final cost = UpgradeStatHelper.costForNextLevel(cat, lvl);
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: EmpireColors.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: EmpireColors.border),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(UpgradeStatHelper.label(cat), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                                    const SizedBox(height: 4),
                                    LinearProgressIndicator(
                                      value: lvl / UpgradeStatHelper.maxLevel,
                                      minHeight: 5,
                                      backgroundColor: EmpireColors.surfaceElevated,
                                      color: EmpireColors.accent,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                onPressed: (owned && !maxed && c.progress.cash >= cost)
                                    ? () => c.buyUpgrade(_inspected, cat)
                                    : null,
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                ),
                                child: Text(maxed ? 'MAX' : '\$$cost', style: const TextStyle(fontSize: 11)),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
          ),
        ],
      ),
    );
  }
}

class _AdExclusiveCard extends StatelessWidget {
  const _AdExclusiveCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.unlocked,
    required this.buttonLabel,
    required this.onWatch,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool unlocked;
  final String buttonLabel;
  final VoidCallback onWatch;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 248,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: EmpireColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: unlocked ? EmpireColors.success.withValues(alpha: 0.55) : EmpireColors.accent.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: unlocked ? EmpireColors.success : EmpireColors.accentBright, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900)),
                Text(subtitle, style: const TextStyle(fontSize: 9.5, color: EmpireColors.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 6),
          unlocked
              ? const Text('OWNED', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: EmpireColors.success))
              : ElevatedButton(
                  onPressed: onWatch,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: EmpireColors.accent,
                    foregroundColor: const Color(0xFF0F172A),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  ),
                  child: Text(buttonLabel, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900)),
                ),
        ],
      ),
    );
  }
}
