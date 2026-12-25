import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../core/constants.dart';
import '../core/logger.dart';

/// Offline-first local storage backed by Hive, with safe in-memory fallback
/// for headless unit tests where platform channels are unavailable.
class LocalStorageService {
  LocalStorageService();

  Box<String>? _progressBox;
  Box<dynamic>? _settingsBox;
  final Map<String, String> _memProgress = {};
  final Map<String, dynamic> _memSettings = {};
  bool _initialized = false;

  Future<void> init({bool useMemoryOnly = false}) async {
    if (_initialized) return;
    if (useMemoryOnly) {
      _initialized = true;
      return;
    }
    try {
      await Hive.initFlutter();
      _progressBox = await Hive.openBox<String>(GameConstants.progressBox);
      _settingsBox = await Hive.openBox<dynamic>(GameConstants.settingsBox);
    } catch (e, st) {
      AppLogger.warn('Storage', 'Falling back to memory store: $e');
      AppLogger.error('Storage', 'Hive init detail', e, st);
    }
    _initialized = true;
  }

  Future<void> saveJson(String key, Map<String, dynamic> value) async {
    final encoded = jsonEncode(value);
    if (_progressBox != null && _progressBox!.isOpen) {
      await _progressBox!.put(key, encoded);
    } else {
      _memProgress[key] = encoded;
    }
  }

  Map<String, dynamic>? loadJson(String key) {
    final raw = (_progressBox != null && _progressBox!.isOpen)
        ? _progressBox!.get(key)
        : _memProgress[key];
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (e) {
      AppLogger.warn('Storage', 'Failed decoding key "$key": $e');
    }
    return null;
  }

  Future<void> setSetting(String key, dynamic value) async {
    if (_settingsBox != null && _settingsBox!.isOpen) {
      await _settingsBox!.put(key, value);
    } else {
      _memSettings[key] = value;
    }
  }

  T getSetting<T>(String key, T fallback) {
    final val = (_settingsBox != null && _settingsBox!.isOpen)
        ? _settingsBox!.get(key)
        : _memSettings[key];
    return val is T ? val : fallback;
  }
}
