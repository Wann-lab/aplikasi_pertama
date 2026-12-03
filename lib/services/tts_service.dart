import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  static final TtsService instance = TtsService._init();
  final FlutterTts _tts = FlutterTts();
  bool _isSpeaking = false;

  TtsService._init() {
    _initTts();
  }

  bool get isSpeaking => _isSpeaking;

  Future<void> _initTts() async {
    try {
      await _tts.setLanguage('id-ID');
      await _tts.setSpeechRate(0.48);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      _tts.setCompletionHandler(() {
        _isSpeaking = false;
      });
    } catch (_) {
      // Safe fallback on simulators/desktop without TTS engine
    }
  }

  Future<void> speak(String text) async {
    try {
      if (_isSpeaking) {
        await stop();
        return;
      }
      _isSpeaking = true;
      await _tts.setLanguage('id-ID');
      await _tts.speak(text);
    } catch (_) {
      _isSpeaking = false;
    }
  }

  Future<void> stop() async {
    try {
      _isSpeaking = false;
      await _tts.stop();
    } catch (_) {
      _isSpeaking = false;
    }
  }
}
