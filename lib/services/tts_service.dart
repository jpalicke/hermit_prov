import 'dart:io';
import 'package:flutter_tts/flutter_tts.dart';
import 'settings_service.dart';

class TtsService {
  static final TtsService instance = TtsService._();
  TtsService._();

  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  Future<void> _init() async {
    if (_initialized) return;
    await _tts.setLanguage('en-US');
    if (Platform.isIOS) {
      await _tts.setSharedInstance(true);
      await _tts.setIosAudioCategory(
        IosTextToSpeechAudioCategory.ambient,
        [
          IosTextToSpeechAudioCategoryOptions.allowBluetooth,
          IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
          IosTextToSpeechAudioCategoryOptions.mixWithOthers,
        ],
        IosTextToSpeechAudioMode.defaultMode,
      );
    }
    _initialized = true;
  }

  Future<void> speak(String text) async {
    if (!SettingsService.instance.ttsEnabled) return;
    await _init();
    await _tts.setSpeechRate(SettingsService.instance.speechRate);
    await _tts.speak(text);
  }

  Future<void> stop() async => _tts.stop();
}
