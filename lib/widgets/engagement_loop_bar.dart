import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Compact horizontal visualization of the core Demolition Empire loop
/// ("Accept contract -> Demolish -> Earn rewards -> Upgrade -> Unlock levels")
/// anchored by the central "SATISFYING DESTRUCTION" ethos.
class EngagementLoopBar extends StatelessWidget {
  const EngagementLoopBar({
    super.key,
    required this.activeStep,
    this.compact = false,
  });

  /// 0: Accept contract, 1: Demolish, 2: Earn rewards, 3: Upgrade, 4: Unlock levels
  final int activeStep;
  final bool compact;

  static const _steps = [
    (label: 'Accept contract', icon: Icons.assignment_turned_in_rounded),
    (label: 'Demolish', icon: Icons.hardware_rounded),
    (label: 'Earn rewards', icon: Icons.paid_rounded),
    (label: 'Upgrade', icon: Icons.upgrade_rounded),
    (label: 'Unlock levels', icon: Icons.lock_open_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 12, vertical: compact ? 4 : 6),
      decoration: BoxDecoration(
        color: EmpireColors.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: EmpireColors.accent.withValues(alpha: 0.30)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < _steps.length; i++) ...[
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: compact ? 4 : 6, vertical: compact ? 3 : 4),
                decoration: BoxDecoration(
                  color: i == activeStep
                      ? EmpireColors.accent.withValues(alpha: 0.22)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                  border: i == activeStep
                      ? Border.all(color: EmpireColors.accent.withValues(alpha: 0.72), width: 1)
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _steps[i].icon,
                      size: compact ? 11 : 13,
                      color: i == activeStep
                          ? EmpireColors.accentBright
                          : (i < activeStep ? EmpireColors.success : EmpireColors.textMuted),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        _steps[i].label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: compact ? 8.5 : 9.5,
                          fontWeight: i == activeStep ? FontWeight.w900 : FontWeight.w700,
                          color: i == activeStep
                              ? EmpireColors.accentBright
                              : EmpireColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (i < _steps.length - 1)
              Icon(
                Icons.arrow_forward_rounded,
                size: compact ? 10 : 12,
                color: EmpireColors.accent.withValues(alpha: 0.6),
              ),
          ],
          if (!compact) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: EmpireColors.accent.withValues(alpha: 0.55)),
                color: EmpireColors.accent.withValues(alpha: 0.10),
              ),
              child: const Text(
                'SATISFYING DESTRUCTION',
                style: TextStyle(
                  fontSize: 7.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.6,
                  color: EmpireColors.accentBright,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
