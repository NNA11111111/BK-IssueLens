import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

class SpeechService {
  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  String _lastWords = '';

  bool _shouldProcessResults = true;

  final Function(String) onResult;

  final Function(bool) onListening;

  SpeechService({required this.onResult, required this.onListening});

  Future<void> initialize() async {
    _speechEnabled = await _speechToText.initialize(
      onStatus: (status) {
        if (kDebugMode) {
          print('Speech recognition status: $status');
        }

        onListening(_speechToText.isListening);
      },
      onError: (errorNotification) {
        if (kDebugMode) {
          print('Speech recognition error: $errorNotification');
        }

        onListening(false);
      },
    );
  }

  Future<void> startListening() async {
    if (!_speechEnabled) {
      await initialize();
    }

    _shouldProcessResults = true;
    _lastWords = '';
    await _speechToText.listen(
      onResult: _onSpeechResult,
      localeId: 'vi_VN',
      pauseFor: const Duration(
          seconds: 3),
    );

    onListening(_speechToText.isListening);
  }

  Future<void> stopListening() async {
    _shouldProcessResults = false;

    await _speechToText.stop();

    onListening(false);
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    if (_shouldProcessResults) {
      _lastWords = result.recognizedWords;

      onResult(_lastWords);
    }
  }

  bool get isListening => _speechToText.isListening;

  bool get isEnabled => _speechEnabled;
}
