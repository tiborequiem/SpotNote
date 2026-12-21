import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages SpotNote's creamy UI sound effects, subtle haptics, and optional
/// cozy rain-on-window ambience. Preferences persist locally across launches.
class CozyFeedbackService {
  CozyFeedbackService._();

  static final CozyFeedbackService instance = CozyFeedbackService._();

  static const String _prefSfx = 'cozy_sfx_enabled';
  static const String _prefHaptics = 'cozy_haptics_enabled';
  static const String _prefRain = 'cozy_rain_enabled';
  static const String _prefRainVolume = 'cozy_rain_volume';

  final ValueNotifier<bool> sfxEnabled = ValueNotifier<bool>(true);
  final ValueNotifier<bool> hapticsEnabled = ValueNotifier<bool>(true);
  final ValueNotifier<bool> rainEnabled = ValueNotifier<bool>(false);
  final ValueNotifier<double> rainVolume = ValueNotifier<double>(0.35);

  bool _initialized = false;
  AudioPlayer? _rainPlayer;
  final List<AudioPlayer> _sfxPool = [];
  int _sfxCursor = 0;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      sfxEnabled.value = prefs.getBool(_prefSfx) ?? true;
      hapticsEnabled.value = prefs.getBool(_prefHaptics) ?? true;
      rainEnabled.value = prefs.getBool(_prefRain) ?? false;
      rainVolume.value = (prefs.getDouble(_prefRainVolume) ?? 0.35).clamp(0.05, 1.0);
    } catch (_) {
      // Keep defaults if preferences are unavailable (e.g., widget tests).
    }

    if (rainEnabled.value) {
      await _startRain();
    }
  }

  AudioPlayer _nextSfxPlayer() {
    if (_sfxPool.length < 3) {
      final AudioPlayer player = AudioPlayer()
        ..setReleaseMode(ReleaseMode.stop);
      _sfxPool.add(player);
      return player;
    }
    final AudioPlayer player = _sfxPool[_sfxCursor % _sfxPool.length];
    _sfxCursor++;
    return player;
  }

  Future<void> _playAsset(String fileName, {double volume = 0.55}) async {
    if (!sfxEnabled.value) return;
    try {
      final AudioPlayer player = _nextSfxPlayer();
      await player.stop();
      await player.setVolume(volume);
      await player.play(AssetSource('sounds/$fileName'));
    } catch (_) {
      // Never block UI interactions if audio playback is unavailable.
    }
  }

  Future<void> _hapticSelection() async {
    if (!hapticsEnabled.value || kIsWeb) return;
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }

  Future<void> _hapticLight() async {
    if (!hapticsEnabled.value || kIsWeb) return;
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  Future<void> playTick() async {
    _hapticSelection();
    await _playAsset('tick.wav', volume: 0.42);
  }

  Future<void> playPopOn() async {
    _hapticSelection();
    await _playAsset('pop_on.wav', volume: 0.55);
  }

  Future<void> playPopOff() async {
    _hapticSelection();
    await _playAsset('pop_off.wav', volume: 0.46);
  }

  Future<void> playChime() async {
    _hapticLight();
    await _playAsset('chime.wav', volume: 0.58);
  }

  Future<void> playCatChirp() async {
    _hapticLight();
    await _playAsset('cat_chirp.wav', volume: 0.62);
  }

  Future<void> setSfxEnabled(bool value) async {
    sfxEnabled.value = value;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefSfx, value);
    } catch (_) {}
    if (value) {
      await _playAsset('pop_on.wav', volume: 0.52);
    }
  }

  Future<void> setHapticsEnabled(bool value) async {
    hapticsEnabled.value = value;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefHaptics, value);
    } catch (_) {}
    if (value) {
      await _hapticLight();
    }
  }

  Future<void> setRainEnabled(bool value) async {
    rainEnabled.value = value;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefRain, value);
    } catch (_) {}
    if (value) {
      await _startRain();
    } else {
      await _stopRain();
    }
  }

  Future<void> setRainVolume(double value) async {
    final double clamped = value.clamp(0.05, 1.0);
    rainVolume.value = clamped;
    try {
      await _rainPlayer?.setVolume(clamped);
    } catch (_) {}
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_prefRainVolume, clamped);
    } catch (_) {}
  }

  Future<void> _startRain() async {
    try {
      _rainPlayer ??= AudioPlayer()..setReleaseMode(ReleaseMode.loop);
      await _rainPlayer!.setVolume(rainVolume.value);
      await _rainPlayer!.play(AssetSource('sounds/rain_loop.wav'));
    } catch (_) {}
  }

  Future<void> _stopRain() async {
    try {
      await _rainPlayer?.stop();
    } catch (_) {}
  }
}
