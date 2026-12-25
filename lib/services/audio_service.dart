import 'package:flame_audio/flame_audio.dart';
import '../core/logger.dart';
import '../models/material_type.dart';

/// Audio service wrapping Flame Audio.
/// Safely no-ops if optional placeholder audio files are not yet bundled under
/// assets/audio/, so offline gameplay and tests never crash.
class AudioService {
  AudioService({this.enabled = true});

  bool enabled;
  final Set<String> _missingAssets = {};
  DateTime _lastImpact = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastHydraulic = DateTime.fromMillisecondsSinceEpoch(0);

  Future<void> _tryPlay(String file, {double volume = 0.7}) async {
    if (!enabled || _missingAssets.contains(file)) return;
    try {
      await FlameAudio.play(file, volume: volume.clamp(0.0, 1.0));
    } catch (e) {
      _missingAssets.add(file);
      AppLogger.info('Audio', 'Optional asset not bundled ($file); muted.');
    }
  }

  Future<void> playImpact(MaterialType material, double intensity) async {
    final now = DateTime.now();
    if (now.difference(_lastImpact).inMilliseconds < 65) return;
    _lastImpact = now;
    final file = switch (material) {
      MaterialType.glass => 'glass_shatter.wav',
      MaterialType.steel => 'metal_impact.wav',
      MaterialType.brick => 'brick_break.wav',
      MaterialType.wood => 'wood_crack.wav',
      _ => 'concrete_crack.wav',
    };
    await _tryPlay(file, volume: (0.25 + intensity * 0.65).clamp(0.2, 0.95));
  }

  Future<void> playRubbleCollapse() => _tryPlay('rubble_collapse.wav', volume: 0.8);
  Future<void> playHydraulicMove() async {
    final now = DateTime.now();
    if (now.difference(_lastHydraulic).inMilliseconds < 240) return;
    _lastHydraulic = now;
    await _tryPlay('hydraulic_move.wav', volume: 0.25);
  }
  Future<void> playWreckingImpact() => _tryPlay('wrecking_ball.wav', volume: 0.9);
  Future<void> playMissionComplete() => _tryPlay('mission_complete.wav', volume: 0.85);
}
