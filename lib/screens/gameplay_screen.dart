import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/empire_controller.dart';
import '../core/theme.dart';
import '../game/controls/touch_controls_overlay.dart';
import '../game/demolition_empire_game.dart';
import '../models/machine_model.dart';
import '../models/mission_model.dart';

class GameplayScreen extends StatefulWidget {
  const GameplayScreen({super.key, required this.mission});

  final MissionDefinition mission;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> with WidgetsBindingObserver {
  late final EmpireController _ctrl;
  late final DemolitionEmpireGame _game;
  final ValueNotifier<HudSnapshot?> _hud = ValueNotifier(null);
  bool _paused = false;
  MissionResultData? _result;
  int _earnedCash = 0;
  bool _doubleClaimed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ctrl = Get.find<EmpireController>();
    _game = DemolitionEmpireGame(
      mission: widget.mission,
      progress: _ctrl.progress,
      audio: _ctrl.audio,
      haptics: _ctrl.haptics,
      quality: _ctrl.graphicsQuality.value,
      controlSensitivity: _ctrl.controlSensitivity.value,
      onHudTick: (snap) => _hud.value = snap,
      onMissionComplete: _handleComplete,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _setPaused(true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _hud.dispose();
    super.dispose();
  }

  void _setPaused(bool p) {
    setState(() => _paused = p);
    _game.paused = p;
  }

  void _handleComplete(MissionResultData res) {
    final earned = _ctrl.applyMissionResult(res);
    setState(() {
      _result = res;
      _earnedCash = earned;
    });
    _game.paused = true;
  }

  Future<void> _switchMachineDialog() async {
    final playable = MachineCatalog.all.where((m) => m.isPlayableInArena).toList();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: EmpireColors.surface,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: playable.map((m) {
              final unlocked = _ctrl.progress.isMachineUnlocked(m.type);
              final selected = _ctrl.progress.selectedMachine == m.type;
              return ActionChip(
                backgroundColor: selected ? EmpireColors.accent : EmpireColors.surfaceElevated,
                label: Text(
                  unlocked ? m.shortName : '${m.shortName} (Locked)',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: selected ? const Color(0xFF0F172A) : EmpireColors.textPrimary,
                  ),
                ),
                onPressed: unlocked
                    ? () {
                        Navigator.pop(context);
                        _game.switchMachine(m.type);
                        _ctrl.selectMachine(m.type);
                      }
                    : null,
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Live Flame Forge2D Arena
          GameWidget(game: _game),

          // Top compact HUD
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: ValueListenableBuilder<HudSnapshot?>(
                  valueListenable: _hud,
                  builder: (_, snap, _) {
                    final pct = snap?.destructionPct ?? 0;
                    final fuel = snap?.fuelPct ?? 100;
                    final target = widget.mission.destructionTargetPct;
                    return Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xCC11161F),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: EmpireColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                widget.mission.title,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(width: 10),
                              SizedBox(
                                width: 88,
                                child: LinearProgressIndicator(
                                  value: (pct / 100).clamp(0.0, 1.0),
                                  minHeight: 7,
                                  backgroundColor: EmpireColors.surfaceElevated,
                                  color: pct >= target ? EmpireColors.success : EmpireColors.accent,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                target > 0 ? '$pct% / $target%' : '$pct%',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xCC11161F),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: EmpireColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.local_gas_station, size: 14, color: EmpireColors.accent),
                              const SizedBox(width: 4),
                              Text('$fuel%', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                              if (snap?.remainingSeconds != null) ...[
                                const SizedBox(width: 8),
                                const Icon(Icons.timer_outlined, size: 14, color: EmpireColors.info),
                                const SizedBox(width: 3),
                                Text('${snap!.remainingSeconds}s', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                              ],
                              const SizedBox(width: 8),
                              const Icon(Icons.recycling_rounded, size: 14, color: EmpireColors.success),
                              const SizedBox(width: 3),
                              Text('${snap?.collectedCount ?? 0}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                        const Spacer(),
                        if (target > 0 && pct >= target)
                          ElevatedButton(
                            onPressed: _game.finishEarlyIfComplete,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: EmpireColors.success,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            ),
                            child: const Text('COMPLETE', style: TextStyle(fontSize: 11)),
                          ),
                        const SizedBox(width: 6),
                        IconButton(
                          tooltip: 'Switch Machine',
                          onPressed: _switchMachineDialog,
                          style: IconButton.styleFrom(backgroundColor: const Color(0xCC11161F)),
                          icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          tooltip: 'Slow Motion',
                          onPressed: _game.toggleSlowMo,
                          style: IconButton.styleFrom(backgroundColor: const Color(0xCC11161F)),
                          icon: Icon(
                            Icons.slow_motion_video_rounded,
                            size: 18,
                            color: (snap?.slowMoActive ?? false) ? EmpireColors.info : EmpireColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          tooltip: 'Pause',
                          onPressed: () => _setPaused(true),
                          style: IconButton.styleFrom(backgroundColor: const Color(0xCC11161F)),
                          icon: const Icon(Icons.pause_rounded, size: 18),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),

          // Simultaneous Multitouch Controls Overlay
          if (!_paused && _result == null)
            SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ValueListenableBuilder<HudSnapshot?>(
                  valueListenable: _hud,
                  builder: (_, snap, _) => TouchControlsOverlay(
                    input: _game.controlInput,
                    activeMachine: _ctrl.progress.selectedMachine,
                    activeAttachment: snap?.attachment ?? _ctrl.progress.selectedAttachment,
                    onSwitchAttachment: (att) {
                      _game.switchAttachment(att);
                      _ctrl.selectAttachment(att);
                    },
                    onResetVehicle: _game.resetVehicle,
                    onToggleCamera: _game.toggleCameraMode,
                    onZoomIn: () => _game.adjustZoom(0.18),
                    onZoomOut: () => _game.adjustZoom(-0.18),
                  ),
                ),
              ),
            ),

          // Pause Modal
          if (_paused && _result == null)
            Container(
              color: const Color(0xAA0A0D12),
              child: Center(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('PAUSED', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ElevatedButton(
                              onPressed: () => _setPaused(false),
                              child: const Text('RESUME'),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton(
                              onPressed: () => Get.off(() => GameplayScreen(mission: widget.mission)),
                              child: const Text('RESTART'),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton(
                              onPressed: () => Get.back(),
                              child: const Text('EXIT'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // Mission Results Modal
          if (_result != null)
            Container(
              color: const Color(0xBB080B10),
              child: Center(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _result!.stars > 0 ? 'CONTRACT COMPLETE!' : 'CONTRACT FAILED',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(
                            3,
                            (i) => Icon(
                              Icons.star_rounded,
                              size: 32,
                              color: i < _result!.stars ? EmpireColors.accent : EmpireColors.border,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Demolished ${_result!.destructionPct}%  •  Earned \$$_earnedCash',
                          style: const TextStyle(fontWeight: FontWeight.w700, color: EmpireColors.success),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_result!.stars > 0 && !_doubleClaimed)
                              OutlinedButton.icon(
                                onPressed: () async {
                                  final ok = await _ctrl.ads.showRewarded(
                                    onRewardEarned: () {
                                      _ctrl.grantBonusCash(_earnedCash);
                                      setState(() {
                                        _doubleClaimed = true;
                                        _earnedCash *= 2;
                                      });
                                    },
                                  );
                                  if (!ok && mounted) {
                                    Get.snackbar('Ad Unavailable', 'Rewarded ad not ready offline.');
                                  }
                                },
                                icon: const Icon(Icons.ondemand_video_rounded, size: 16),
                                label: const Text('2× REWARD (AD)'),
                              ),
                            const SizedBox(width: 10),
                            ElevatedButton(
                              onPressed: () async {
                                await _ctrl.ads.maybeShowMissionInterstitial(
                                  adsRemoved: _ctrl.progress.adsRemoved,
                                );
                                Get.back();
                              },
                              child: const Text('CONTINUE'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
