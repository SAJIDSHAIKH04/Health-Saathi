import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';

/// Wraps speech_to_text with microphone permission handling for voice
/// input in the chat / AI assistant screens.
class SttService {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isInitialized = false;

  Future<bool> init() async {
    final micStatus = await Permission.microphone.request();
    if (!micStatus.isGranted) {
      return false;
    }
    _isInitialized = await _speech.initialize(
      onError: (error) => print('STT error: ${error.errorMsg}'),
      onStatus: (status) => print('STT status: $status'),
    );
    return _isInitialized;
  }

  bool get isListening => _speech.isListening;
  bool get isAvailable => _isInitialized;

  Future<void> startListening({
    required void Function(String recognizedText) onResult,
    String localeId = 'en_US',
  }) async {
    if (!_isInitialized) {
      final ok = await init();
      if (!ok) return;
    }
    await _speech.listen(
      onResult: (result) => onResult(result.recognizedWords),
      localeId: localeId,
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 4),
    );
  }

  Future<void> stopListening() async {
    await _speech.stop();
  }

  Future<void> cancel() async {
    await _speech.cancel();
  }
}
