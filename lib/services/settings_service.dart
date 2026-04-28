import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static late SettingsService _instance;
  static SettingsService get instance => _instance;

  final SharedPreferences _prefs;
  SettingsService._(this._prefs);

  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _instance = SettingsService._(prefs);
  }

  bool get ttsEnabled => _prefs.getBool('tts_enabled') ?? true;
  Future<void> setTtsEnabled(bool v) async => _prefs.setBool('tts_enabled', v);

  double get speechRate => _prefs.getDouble('speech_rate') ?? 0.875;
  Future<void> setSpeechRate(double v) async => _prefs.setDouble('speech_rate', v);

  bool get hapticsEnabled => _prefs.getBool('haptics_enabled') ?? true;
  Future<void> setHapticsEnabled(bool v) async => _prefs.setBool('haptics_enabled', v);
}
