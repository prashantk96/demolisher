import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../models/machine_model.dart';
import '../machinery/machine_controls.dart';

/// Responsive simultaneous-multitouch controls tailored for phones & tablets.
class TouchControlsOverlay extends StatelessWidget {
  const TouchControlsOverlay({
    super.key,
    required this.input,
    required this.activeMachine,
    required this.activeAttachment,
    required this.onSwitchAttachment,
    required this.onResetVehicle,
    required this.onToggleCamera,
    required this.onZoomIn,
    required this.onZoomOut,
  });

  final MachineControlInput input;
  final MachineType activeMachine;
  final ExcavatorAttachment activeAttachment;
  final ValueChanged<ExcavatorAttachment> onSwitchAttachment;
  final VoidCallback onResetVehicle;
  final VoidCallback onToggleCamera;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  @override
  Widget build(BuildContext context) {
    final isExcavator = activeMachine == MachineType.excavator;
    return IgnorePointer(
      ignoring: false,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // LEFT SIDE: Drive controls
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _MiniIconButton(icon: Icons.refresh, tooltip: 'Reset Vehicle', onTap: onResetVehicle),
                    const SizedBox(width: 6),
                    _MiniIconButton(icon: Icons.videocam, tooltip: 'Toggle Camera', onTap: onToggleCamera),
                    const SizedBox(width: 6),
                    _MiniIconButton(icon: Icons.zoom_in, tooltip: 'Zoom In', onTap: onZoomIn),
                    const SizedBox(width: 6),
                    _MiniIconButton(icon: Icons.zoom_out, tooltip: 'Zoom Out', onTap: onZoomOut),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _HoldPadButton(
                      icon: Icons.arrow_back_rounded,
                      label: 'REV',
                      onChanged: (down) => input.moveLeft = down,
                    ),
                    const SizedBox(width: 10),
                    _HoldPadButton(
                      icon: Icons.arrow_forward_rounded,
                      label: 'FWD',
                      onChanged: (down) => input.moveRight = down,
                    ),
                  ],
                ),
              ],
            ),

            // RIGHT SIDE: Hydraulic arm & attachment controls
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (isExcavator) ...[
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: const Color(0xCC11161F),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: EmpireColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: ExcavatorAttachment.values.map((att) {
                        final selected = att == activeAttachment;
                        final label = switch (att) {
                          ExcavatorAttachment.breaker => 'BRK',
                          ExcavatorAttachment.crusher => 'CRS',
                          ExcavatorAttachment.grapple => 'GRP',
                          ExcavatorAttachment.bucket => 'BKT',
                        };
                        return InkWell(
                          onTap: () => onSwitchAttachment(att),
                          borderRadius: BorderRadius.circular(7),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                            decoration: BoxDecoration(
                              color: selected ? EmpireColors.accent : Colors.transparent,
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Text(
                              label,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: selected ? const Color(0xFF0F172A) : EmpireColors.textSecondary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                Row(
                  children: [
                    _HoldPadButton(
                      icon: Icons.keyboard_arrow_up_rounded,
                      label: 'BOOM+',
                      size: 52,
                      onChanged: (down) => input.boomUp = down,
                    ),
                    const SizedBox(width: 8),
                    _HoldPadButton(
                      icon: Icons.keyboard_arrow_down_rounded,
                      label: 'BOOM-',
                      size: 52,
                      onChanged: (down) => input.boomDown = down,
                    ),
                    const SizedBox(width: 8),
                    _HoldPadButton(
                      icon: Icons.unfold_more_rounded,
                      label: 'STICK+',
                      size: 52,
                      onChanged: (down) => input.stickExtend = down,
                    ),
                    const SizedBox(width: 8),
                    _HoldPadButton(
                      icon: Icons.unfold_less_rounded,
                      label: 'STICK-',
                      size: 52,
                      onChanged: (down) => input.stickRetract = down,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _HoldPadButton(
                      icon: Icons.rotate_left_rounded,
                      label: 'ROT L',
                      size: 46,
                      onChanged: (down) => input.attachLeft = down,
                    ),
                    const SizedBox(width: 8),
                    _HoldPadButton(
                      icon: Icons.rotate_right_rounded,
                      label: 'ROT R',
                      size: 46,
                      onChanged: (down) => input.attachRight = down,
                    ),
                    const SizedBox(width: 10),
                    _HoldPadButton(
                      icon: Icons.bolt_rounded,
                      label: 'ENGAGE',
                      size: 62,
                      accent: true,
                      onChanged: (down) => input.activate = down,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _HoldPadButton extends StatefulWidget {
  const _HoldPadButton({
    required this.icon,
    required this.label,
    required this.onChanged,
    this.size = 58,
    this.accent = false,
  });

  final IconData icon;
  final String label;
  final ValueChanged<bool> onChanged;
  final double size;
  final bool accent;

  @override
  State<_HoldPadButton> createState() => _HoldPadButtonState();
}

class _HoldPadButtonState extends State<_HoldPadButton> {
  bool _pressed = false;

  void _set(bool v) {
    if (_pressed == v) return;
    setState(() => _pressed = v);
    widget.onChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.accent
        ? (_pressed ? EmpireColors.accentBright : EmpireColors.accent)
        : (_pressed ? const Color(0xEE2B3442) : const Color(0xBB11161F));
    final fg = widget.accent ? const Color(0xFF0F172A) : EmpireColors.textPrimary;

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: widget.accent ? EmpireColors.accentBright : EmpireColors.border,
            width: _pressed ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(widget.icon, color: fg, size: widget.size * 0.42),
            Text(
              widget.label,
              style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900, color: fg),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniIconButton extends StatelessWidget {
  const _MiniIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: const Color(0xBB11161F),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: EmpireColors.border),
          ),
          child: Icon(icon, size: 16, color: EmpireColors.textPrimary),
        ),
      ),
    );
  }
}
