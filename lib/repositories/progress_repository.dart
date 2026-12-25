import '../models/player_progress.dart';
import '../storage/local_storage.dart';

class ProgressRepository {
  ProgressRepository(this._storage);

  static const _progressKey = 'player_progress';
  final LocalStorageService _storage;

  PlayerProgress load() {
    final json = _storage.loadJson(_progressKey);
    if (json == null) return PlayerProgress();
    return PlayerProgress.fromJson(json);
  }

  Future<void> save(PlayerProgress progress) async {
    await _storage.saveJson(_progressKey, progress.toJson());
  }

  bool get soundEnabled => _storage.getSetting<bool>('sound_enabled', true);
  Future<void> setSoundEnabled(bool v) => _storage.setSetting('sound_enabled', v);

  bool get hapticsEnabled => _storage.getSetting<bool>('haptics_enabled', true);
  Future<void> setHapticsEnabled(bool v) => _storage.setSetting('haptics_enabled', v);

  double get controlSensitivity =>
      _storage.getSetting<double>('control_sensitivity', 1.0);
  Future<void> setControlSensitivity(double v) =>
      _storage.setSetting('control_sensitivity', v);

  String get graphicsPreset =>
      _storage.getSetting<String>('graphics_preset', 'high');
  Future<void> setGraphicsPreset(String v) =>
      _storage.setSetting('graphics_preset', v);
}
