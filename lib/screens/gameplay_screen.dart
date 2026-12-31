import 'dart:convert';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../controllers/empire_controller.dart';
import '../core/theme.dart';
import '../game/controls/touch_controls_overlay.dart';
import '../game/demolition_empire_game.dart';
import '../models/career_model.dart';
import '../models/machine_model.dart';
import '../models/material_type.dart' as gm;
import '../models/mission_model.dart';
import '../widgets/celebration_overlay.dart';
import '../widgets/engagement_loop_bar.dart';

/// Full-screen 3D WebGL GameplayScreen backed by our offline hardware-accelerated
/// 3D engine (with live bidirectional EmpireBridge to GetX/Hive), plus an
/// optional 2D Forge2D classic mode toggle if WebView is unavailable.
class GameplayScreen extends StatefulWidget {
  const GameplayScreen({super.key, required this.mission, this.startIn2D = false});

  final MissionDefinition mission;
  final bool startIn2D;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> with WidgetsBindingObserver {
  late final EmpireController _ctrl;
  WebViewController? _webCtrl;
  DemolitionEmpireGame? _game2D;
  bool _use2D = false;
  bool _webReady = false;
  bool _paused = false;
  bool _showBriefing = false;
  bool _adTurboActive = false;

  // Throttled HUD state
  int _pct = 0;
  int _fuel = 100;
  int? _remaining;
  int _collected = 0;
  int _combo = 0;
  bool _protectedIntact = true;
  MissionResultData? _result;
  int _earnedCash = 0;
  int _bestCombo = 0;
  int _missionScore = 0;
  bool _doubleClaimed = false;
  double _safeL = 0, _safeT = 0, _safeR = 0, _safeB = 0;
  String _lastSafeKey = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ctrl = Get.find<EmpireController>();
    _showBriefing = widget.mission.type != MissionType.sandbox;
    _adTurboActive = widget.mission.type != MissionType.sandbox && _ctrl.consumeAdTurboCharge();
    _use2D = widget.startIn2D;
    if (_use2D) {
      _init2D();
    } else {
      _init3D();
    }
  }

  void _init3D() {
    try {
      final wc = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(const Color(0xFF090C12))
        ..addJavaScriptChannel(
          'EmpireBridge',
          onMessageReceived: (msg) => _handleBridgeMessage(msg.message),
        )
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageFinished: (_) {
              _pushMissionTo3D();
              if (mounted) setState(() => _webReady = true);
            },
            onWebResourceError: (_) {
              if (mounted && !_webReady) {
                setState(() {
                  _use2D = true;
                  _init2D();
                });
              }
            },
          ),
        )
        ..loadFlutterAsset('assets/game3d/demolition_empire_3d.html');
      _webCtrl = wc;
    } catch (_) {
      _use2D = true;
      _init2D();
    }
  }

  void _init2D() {
    _game2D ??= DemolitionEmpireGame(
      mission: widget.mission,
      progress: _ctrl.progress,
      audio: _ctrl.audio,
      haptics: _ctrl.haptics,
      quality: _ctrl.graphicsQuality.value,
      controlSensitivity: _ctrl.controlSensitivity.value,
      onHudTick: (snap) {
        if (!mounted) return;
        setState(() {
          _pct = snap.destructionPct;
          _fuel = snap.fuelPct;
          _remaining = snap.remainingSeconds;
          _collected = snap.collectedCount;
          _protectedIntact = snap.protectedIntact;
        });
      },
      onMissionComplete: _handleComplete,
    );
  }

  Map<String, dynamic> _missionConfigJson() {
    final m = widget.mission;
    final p = _ctrl.progress;
    final mach = p.selectedMachine;
    final powerMult = UpgradeStatHelper.multiplier(
      p.upgradeLevel(mach, UpgradeCategory.hydraulicPower) +
          p.upgradeLevel(mach, UpgradeCategory.attachmentStrength),
    );
    final speedMult = UpgradeStatHelper.multiplier(
      p.upgradeLevel(mach, UpgradeCategory.enginePower),
    );
    final fuelMult = UpgradeStatHelper.multiplier(
      p.upgradeLevel(mach, UpgradeCategory.fuelEfficiency),
    );
    final turboActive = _adTurboActive;
    final nitroOwned = p.adUnlockedItems.contains('nitro_breaker_tip');
    final finalPower = powerMult * (turboActive ? 1.25 : 1.0) * (nitroOwned ? 1.12 : 1.0);
    final skin = MachineSkinCatalog.byId(p.selectedSkin);
    final upgradeTier = p.totalUpgradeLevel(mach);
    return {
      'missionId': m.id,
      'worldId': m.worldId,
      'seed': m.seed,
      'floors': m.floors,
      'rooms': m.rooms,
      'difficulty': m.difficulty,
      'primaryMaterial': m.primaryMaterial.name,
      'targetPct': m.destructionTargetPct,
      'timeLimitSeconds': m.timeLimitSeconds,
      'fuelLimit': m.fuelLimit ?? 100.0,
      'hasProtectedStructure': m.hasProtectedStructure,
      'isSandbox': m.type == MissionType.sandbox,
      'powerMult': finalPower,
      'speedMult': speedMult,
      'fuelMult': fuelMult,
      'sensitivity': _ctrl.controlSensitivity.value,
      'shakeIntensity': _ctrl.shakeIntensity.value,
      'targetFps': _ctrl.targetFps.value,
      'skinTint': skin.rgb,
      'skinMetalBoost': skin.metalBoost,
      'upgradeTier': upgradeTier,
      'quality': _ctrl.graphicsQuality.value.name,
      'soundEnabled': _ctrl.soundEnabled.value,
      'ownsDozer': p.isMachineUnlocked(MachineType.bulldozer),
      'ownsCrane': p.isMachineUnlocked(MachineType.wreckingCrane),
      'adTurboActive': turboActive,
      'initialTool': mach.name,
      'recommendedTool': m.recommendedTool,
      'safeArea': {
        'left': _safeL.round(),
        'top': _safeT.round(),
        'right': _safeR.round(),
        'bottom': _safeB.round(),
      },
    };
  }

  void _pushSafeAreaTo3D() {
    final wc = _webCtrl;
    if (wc == null) return;
    final l = _safeL.round(), t = _safeT.round(), r = _safeR.round(), b = _safeB.round();
    wc.runJavaScript('window.EmpireEngine && window.EmpireEngine.setSafeArea($l,$t,$r,$b);');
  }

  void _pushMissionTo3D() {
    final wc = _webCtrl;
    if (wc == null) return;
    final encoded = jsonEncode(jsonEncode(_missionConfigJson()));
    wc.runJavaScript('window.EmpireEngine && window.EmpireEngine.loadMission($encoded);');
  }

  Future<void> _handleBridgeMessage(String raw) async {
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final type = data['type'] as String?;
      if (type == 'ready') {
        _pushMissionTo3D();
        if (mounted && !_webReady) setState(() => _webReady = true);
      } else if (type == 'requestAdUnlock') {
        final item = (data['item'] as String? ?? '').replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '');
        final label = data['label'] as String? ?? item;
        final ok = await _ctrl.ads.showRewarded(
          onRewardEarned: () {
            _webCtrl?.runJavaScript(
              "window.EmpireEngine && window.EmpireEngine.grantAdUnlock('$item');",
            );
          },
        );
        if (!ok && mounted) {
          Get.snackbar(
            'Ad Unavailable',
            'Rewarded ad for $label is not ready right now (check connection).',
            snackPosition: SnackPosition.TOP,
            backgroundColor: const Color(0xEE1A202B),
            colorText: Colors.white,
          );
        }
      } else if (type == 'haptic') {
        final k = data['kind'] as String? ?? 'light';
        if (k == 'heavy') {
          _ctrl.haptics.heavy();
        } else if (k == 'medium') {
          _ctrl.haptics.medium();
        } else {
          _ctrl.haptics.light();
        }
      } else if (type == 'hud') {
        if (!mounted) return;
        setState(() {
          _pct = (data['destructionPct'] as num?)?.toInt() ?? _pct;
          _fuel = (data['fuelPct'] as num?)?.toInt() ?? _fuel;
          _remaining = (data['remainingSeconds'] as num?)?.toInt();
          _collected = (data['collectedCount'] as num?)?.toInt() ?? _collected;
          _combo = (data['combo'] as num?)?.toInt() ?? 0;
          _protectedIntact = data['protectedIntact'] as bool? ?? true;
        });
      } else if (type == 'missionComplete') {
        final mats = <gm.MaterialType, int>{};
        final rawMats = data['collectedMaterials'] as Map<String, dynamic>? ?? {};
        rawMats.forEach((k, v) {
          final parsed = gm.MaterialType.values.firstWhere(
            (e) => e.name == k,
            orElse: () => gm.MaterialType.mixedWaste,
          );
          mats[parsed] = (v as num).toInt();
        });
        _bestCombo = (data['bestCombo'] as num?)?.toInt() ?? 0;
        _missionScore = (data['score'] as num?)?.toInt() ?? 0;
        _handleComplete(
          MissionResultData(
            mission: widget.mission,
            destructionPct: (data['destructionPct'] as num?)?.toInt() ?? _pct,
            stars: (data['stars'] as num?)?.toInt() ?? 0,
            blocksDestroyed: (data['blocksDestroyed'] as num?)?.toInt() ?? 0,
            collectedMaterials: mats,
            protectedIntact: data['protectedIntact'] as bool? ?? true,
            elapsedSeconds: (data['elapsedSeconds'] as num?)?.toDouble() ?? 0,
          ),
        );
      }
    } catch (_) {}
  }

  void _setPaused(bool p) {
    setState(() => _paused = p);
    _webCtrl?.runJavaScript(
      p
          ? 'window.EmpireEngine && (window.EmpireEngine.stopTour(), window.EmpireEngine.setPaused(true));'
          : 'window.EmpireEngine && window.EmpireEngine.setPaused(false);',
    );
    if (_game2D != null) _game2D!.paused = p;
  }

  void _handleComplete(MissionResultData res) {
    final earned = _ctrl.applyMissionResult(res, combo: _bestCombo, score: _missionScore);
    if (!mounted) return;
    setState(() {
      _result = res;
      _earnedCash = earned;
    });
    if (res.stars > 0) {
      _ctrl.haptics.heavy();
    } else {
      _webCtrl?.runJavaScript('window.EmpireEngine && window.EmpireEngine.setPaused(true);');
    }
    if (_game2D != null) _game2D!.paused = true;
  }

  void _finishEarly() {
    if (_use2D) {
      _game2D?.finishEarlyIfComplete();
    } else {
      _webCtrl?.runJavaScript('window.EmpireEngine && window.EmpireEngine.finishEarly();');
    }
  }

  void _restartMission() {
    setState(() {
      _result = null;
      _paused = false;
      _pct = 0;
      _fuel = 100;
      _combo = 0;
      _bestCombo = 0;
      _missionScore = 0;
      _collected = 0;
      _doubleClaimed = false;
    });
    if (_use2D) {
      Get.off(() => GameplayScreen(mission: widget.mission, startIn2D: true));
    } else {
      _webCtrl?.runJavaScript('window.EmpireEngine && window.EmpireEngine.setPaused(false); window.EmpireEngine.resetMission();');
    }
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final target = widget.mission.destructionTargetPct;
    final pad = MediaQuery.paddingOf(context);
    final vpad = MediaQuery.viewPaddingOf(context);
    _safeL = pad.left > vpad.left ? pad.left : vpad.left;
    _safeT = pad.top > vpad.top ? pad.top : vpad.top;
    _safeR = pad.right > vpad.right ? pad.right : vpad.right;
    _safeB = pad.bottom > vpad.bottom ? pad.bottom : vpad.bottom;
    final safeKey = '${_safeL.round()}_${_safeT.round()}_${_safeR.round()}_${_safeB.round()}';
    if (!_use2D && _webReady && safeKey != _lastSafeKey) {
      _lastSafeKey = safeKey;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _pushSafeAreaTo3D();
      });
    }
    return Scaffold(
      backgroundColor: const Color(0xFF090C12),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Live 3D WebGL Engine (default) or 2D Forge2D classic fallback
          if (_use2D && _game2D != null)
            GameWidget(game: _game2D!)
          else if (_webCtrl != null)
            WebViewWidget(controller: _webCtrl!),

          // Sleek loading overlay while WebGL initializes
          if (!_use2D && !_webReady)
            Container(
              color: const Color(0xFF090C12),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: EmpireColors.accent),
                    SizedBox(height: 12),
                    Text(
                      'LOADING 3D DEMOLITION ARENA...',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.5, color: EmpireColors.accent),
                    ),
                  ],
                ),
              ),
            ),

          // Compact Top HUD Overlay (Shared across 3D & 2D!)
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xCC0B0F18),
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.mission.title,
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 86,
                            child: LinearProgressIndicator(
                              value: (_pct / 100).clamp(0.0, 1.0),
                              minHeight: 7,
                              backgroundColor: Colors.white12,
                              color: _pct >= target ? EmpireColors.success : EmpireColors.accent,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            target > 0 ? '$_pct%/$target%' : '$_pct%',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xCC0B0F18),
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.local_gas_station, size: 13, color: EmpireColors.accent),
                          const SizedBox(width: 3),
                          Text('$_fuel%', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                          if (_remaining != null) ...[
                            const SizedBox(width: 8),
                            const Icon(Icons.timer_outlined, size: 13, color: EmpireColors.info),
                            const SizedBox(width: 2),
                            Text('${_remaining}s', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                          ],
                          const SizedBox(width: 8),
                          const Icon(Icons.recycling_rounded, size: 13, color: EmpireColors.success),
                          const SizedBox(width: 2),
                          Text('$_collected', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                          if (_combo >= 3) ...[
                            const SizedBox(width: 8),
                            Text('×$_combo', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: EmpireColors.accentBright)),
                          ],
                          if (widget.mission.hasProtectedStructure) ...[
                            const SizedBox(width: 8),
                            Icon(
                              _protectedIntact ? Icons.shield_rounded : Icons.gpp_bad_rounded,
                              size: 14,
                              color: _protectedIntact ? EmpireColors.success : EmpireColors.danger,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Spacer(),
                    if (target > 0 && _pct >= target)
                      ElevatedButton(
                        onPressed: _finishEarly,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: EmpireColors.success,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        ),
                        child: const Text('FINISH', style: TextStyle(fontSize: 11)),
                      ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () => Get.off(() => GameplayScreen(mission: widget.mission, startIn2D: !_use2D)),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xCC0B0F18),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Text(
                          _use2D ? '3D' : '2D',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: EmpireColors.accent),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      onPressed: () => setState(() => _showBriefing = !_showBriefing),
                      tooltip: 'Mission Briefing',
                      style: IconButton.styleFrom(
                        backgroundColor: _showBriefing
                            ? EmpireColors.accent.withValues(alpha: 0.35)
                            : const Color(0xCC0B0F18),
                      ),
                      icon: const Icon(Icons.headset_mic_rounded, size: 17, color: EmpireColors.accentBright),
                    ),
                    if (!_use2D) ...[
                      const SizedBox(width: 4),
                      IconButton(
                        onPressed: () {
                          setState(() => _showBriefing = false);
                          _webCtrl?.runJavaScript('window.EmpireEngine && window.EmpireEngine.startTour();');
                        },
                        tooltip: 'How to Finish (Guide)',
                        style: IconButton.styleFrom(backgroundColor: const Color(0xCC0B0F18)),
                        icon: const Icon(Icons.help_outline_rounded, size: 17, color: EmpireColors.accentBright),
                      ),
                    ],
                    const SizedBox(width: 4),
                    IconButton(
                      onPressed: () => _setPaused(true),
                      style: IconButton.styleFrom(backgroundColor: const Color(0xCC0B0F18)),
                      icon: const Icon(Icons.pause_rounded, size: 18),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Live Foreman Marcus Radio Briefing Card (WHAT / WHY / HOW over rotating 3D site!)
          if (_showBriefing && !_paused && _result == null && (_webReady || _use2D))
            SafeArea(
              child: Align(
                alignment: Alignment.centerRight,
                child: Container(
                  width: 325,
                  margin: const EdgeInsets.only(right: 12, top: 44, bottom: 56),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xE60B0F18),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: EmpireColors.accent.withValues(alpha: 0.65), width: 1.2),
                    boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 18)],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.headset_mic_rounded, size: 16, color: EmpireColors.accent),
                            const SizedBox(width: 6),
                            const Expanded(
                              child: Text(
                                'CONTRACT BRIEFING • FOREMAN RADIO',
                                style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, color: EmpireColors.accentBright, letterSpacing: 0.6),
                              ),
                            ),
                            InkWell(
                              onTap: () => setState(() => _showBriefing = false),
                              child: const Icon(Icons.close_rounded, size: 16, color: Colors.white70),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.mission.clientName,
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: EmpireColors.textSecondary),
                        ),
                        const SizedBox(height: 6),
                        _HudBriefRow(tag: 'WHAT', color: EmpireColors.info, text: widget.mission.targetWhat),
                        const SizedBox(height: 5),
                        _HudBriefRow(tag: 'WHY', color: EmpireColors.accent, text: widget.mission.storyWhy),
                        const SizedBox(height: 5),
                        _HudBriefRow(tag: 'HOW', color: EmpireColors.success, text: widget.mission.methodHow),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              setState(() => _showBriefing = false);
                              if (!_use2D) {
                                _webCtrl?.runJavaScript('window.EmpireEngine && window.EmpireEngine.startTourIfFirst();');
                              }
                            },
                            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 8)),
                            icon: const Icon(Icons.check_rounded, size: 16),
                            label: const Text('COPY THAT — START DEMO', style: TextStyle(fontSize: 11)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // Classic 2D Forge2D multitouch controls when in 2D mode
          if (_use2D && _game2D != null && !_paused && _result == null)
            SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: TouchControlsOverlay(
                  input: _game2D!.controlInput,
                  activeMachine: _ctrl.progress.selectedMachine,
                  activeAttachment: _ctrl.progress.selectedAttachment,
                  onSwitchAttachment: (att) {
                    _game2D!.switchAttachment(att);
                    _ctrl.selectAttachment(att);
                  },
                  onResetVehicle: _game2D!.resetVehicle,
                  onToggleCamera: _game2D!.toggleCameraMode,
                  onZoomIn: () => _game2D!.adjustZoom(0.18),
                  onZoomOut: () => _game2D!.adjustZoom(-0.18),
                ),
              ),
            ),

          // Pause Modal
          if (_paused && _result == null)
            Container(
              color: const Color(0xAA070A10),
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
                            ElevatedButton(onPressed: () => _setPaused(false), child: const Text('RESUME')),
                            const SizedBox(width: 10),
                            OutlinedButton(onPressed: _restartMission, child: const Text('RESTART')),
                            const SizedBox(width: 10),
                            OutlinedButton(onPressed: () => Get.back(), child: const Text('EXIT')),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // Mission Results Modal + Achievement Celebration Overlay
          if (_result != null)
            Positioned.fill(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(color: Color(_result!.stars > 0 ? 0x99070A10 : 0xCC070A10)),
                  if (_result!.stars > 0)
                    CelebrationOverlay(stars: _result!.stars),
                  Center(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.72, end: 1.0),
                      duration: const Duration(milliseconds: 520),
                      curve: Curves.elasticOut,
                      builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 440),
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                        decoration: BoxDecoration(
                          color: const Color(0xEC111722),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _result!.stars > 0
                                ? EmpireColors.accent.withValues(alpha: 0.85)
                                : EmpireColors.danger.withValues(alpha: 0.65),
                            width: 1.8,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (_result!.stars > 0 ? EmpireColors.accent : EmpireColors.danger)
                                  .withValues(alpha: 0.35),
                              blurRadius: 34,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_result!.stars > 0)
                              Container(
                                width: 54,
                                height: 54,
                                margin: const EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFFDE68A), Color(0xFFF59E0B), Color(0xFFEA580C)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: EmpireColors.accent.withValues(alpha: 0.55),
                                      blurRadius: 18,
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.emoji_events_rounded, size: 32, color: Color(0xFF1E1B10)),
                              ),
                            Text(
                              _result!.stars >= 3
                                  ? 'MASTER DEMOLITION!'
                                  : _result!.stars == 2
                                      ? 'GREAT WORK, BOSS!'
                                      : _result!.stars == 1
                                          ? 'CONTRACT CLEARED!'
                                          : 'CONTRACT FAILED',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.8,
                                color: _result!.stars > 0 ? const Color(0xFFFEF3C7) : Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(3, (i) {
                                final earned = i < _result!.stars;
                                return TweenAnimationBuilder<double>(
                                  tween: Tween(begin: earned ? 0.0 : 1.0, end: 1.0),
                                  duration: Duration(milliseconds: 380 + i * 190),
                                  curve: Curves.elasticOut,
                                  builder: (_, s, child) => Transform.scale(scale: s, child: child),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 4),
                                    child: Icon(
                                      Icons.star_rounded,
                                      size: earned ? 40 : 34,
                                      color: earned ? const Color(0xFFFBBF24) : EmpireColors.border,
                                      shadows: earned
                                          ? [
                                              Shadow(
                                                color: EmpireColors.accent.withValues(alpha: 0.85),
                                                blurRadius: 14,
                                              ),
                                            ]
                                          : null,
                                    ),
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 10),
                            if (_ctrl.lastLeveledUp || _ctrl.lastRankedUp)
                              Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFF59E0B), Color(0xFFEA580C)],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _ctrl.lastRankedUp
                                      ? 'LEVEL ${_ctrl.lastNewLevel} • ${_ctrl.careerStage.title.toUpperCase()}!'
                                      : 'LEVEL UP! NOW LV.${_ctrl.lastNewLevel}',
                                  style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: Color(0xFF1A1205), letterSpacing: 0.6),
                                ),
                              ),
                            if (_ctrl.lastUnlockedMachineNames.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Text(
                                  'GARAGE UNLOCKED: ${_ctrl.lastUnlockedMachineNames.join(', ').toUpperCase()}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: EmpireColors.info, letterSpacing: 0.5),
                                ),
                              ),
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: _earnedCash.toDouble()),
                              duration: const Duration(milliseconds: 850),
                              curve: Curves.easeOutCubic,
                              builder: (_, val, _) => Text(
                                _result!.stars > 0
                                    ? '+\$${val.round()} COINS EARNED'
                                    : 'Earned \$${val.round()} coins',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.6,
                                  color: _result!.stars > 0 ? EmpireColors.success : EmpireColors.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 5,
                              alignment: WrapAlignment.center,
                              children: [
                                if (_ctrl.lastBaseReward > 0)
                                  _ResultStatChip(label: 'BASE', value: '\$${_ctrl.lastBaseReward}', color: EmpireColors.textPrimary),
                                if (_ctrl.lastPerfectBonus > 0)
                                  _ResultStatChip(label: 'PERFECT +50%', value: '+\$${_ctrl.lastPerfectBonus}', color: const Color(0xFFFDE68A)),
                                if (_ctrl.lastPrecisionBonus > 0)
                                  _ResultStatChip(label: 'PRECISION +25%', value: '+\$${_ctrl.lastPrecisionBonus}', color: EmpireColors.info),
                                if (_ctrl.lastRecyclingBonus > 0)
                                  _ResultStatChip(label: 'RECYCLE +${_ctrl.lastRecyclingBonusPct}%', value: '+\$${_ctrl.lastRecyclingBonus}', color: EmpireColors.success),
                                if (_missionScore > 0)
                                  _ResultStatChip(label: 'SCORE', value: '$_missionScore', color: const Color(0xFFFDE68A)),
                                _ResultStatChip(label: 'CLEARED', value: '${_result!.destructionPct}%', color: EmpireColors.accentBright),
                                if (_bestCombo >= 3)
                                  _ResultStatChip(label: 'MAX CHAIN', value: '×$_bestCombo', color: const Color(0xFFFB7185)),
                                if (_ctrl.lastXpEarned > 0)
                                  _ResultStatChip(label: 'XP', value: '+${_ctrl.lastXpEarned}', color: EmpireColors.success),
                                if (_ctrl.lastPartsEarned > 0)
                                  _ResultStatChip(label: 'PARTS', value: '+${_ctrl.lastPartsEarned}', color: EmpireColors.accentBright),
                                if (_ctrl.lastBlueprintsEarned > 0)
                                  _ResultStatChip(label: 'BP', value: '+${_ctrl.lastBlueprintsEarned}', color: EmpireColors.info),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const EngagementLoopBar(activeStep: 2, compact: true),
                            if (_result!.stars > 0)
                              Container(
                                margin: const EdgeInsets.only(top: 10),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: EmpireColors.surfaceElevated.withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: EmpireColors.success.withValues(alpha: 0.35)),
                                ),
                                child: Text(
                                  widget.mission.debriefNote,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 11, color: EmpireColors.textPrimary, fontStyle: FontStyle.italic),
                                ),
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
                                    icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                                    label: const Text('2× BONUS'),
                                  ),
                                const SizedBox(width: 10),
                                ElevatedButton.icon(
                                  onPressed: () async {
                                    await _ctrl.ads.maybeShowMissionInterstitial(
                                      adsRemoved: _ctrl.progress.adsRemoved,
                                    );
                                    Get.back();
                                  },
                                  icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                                  label: const Text('CONTINUE'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ResultStatChip extends StatelessWidget {
  const _ResultStatChip({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: EmpireColors.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label ', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: EmpireColors.textSecondary)),
          Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: color)),
        ],
      ),
    );
  }
}

class _HudBriefRow extends StatelessWidget {
  const _HudBriefRow({required this.tag, required this.color, required this.text});
  final String tag;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          padding: const EdgeInsets.symmetric(vertical: 2),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            tag,
            style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: color, letterSpacing: 0.5),
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 10.5, color: EmpireColors.textPrimary, height: 1.25),
          ),
        ),
      ],
    );
  }
}
