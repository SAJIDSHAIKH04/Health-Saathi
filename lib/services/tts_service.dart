import 'package:flutter_tts/flutter_tts.dart';

/// Wraps flutter_tts to speak procedure steps / chat responses aloud in
/// the user's selected language.
class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _enabled = true;

  Future<void> init() async {
    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1.0);
    await _tts.setVolume(1.0);
  }

  bool get isEnabled => _enabled;

  void setEnabled(bool enabled) {
    _enabled = enabled;
    if (!enabled) stop();
  }

  Future<void> setLanguage(String ttsLocale) async {
    await _tts.setLanguage(ttsLocale);
  }

  Future<void> speak(String text) async {
    if (!_enabled || text.trim().isEmpty) return;
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _tts.stop();
  }

  Future<void> dispose() async {
    await _tts.stop();
  }
}
