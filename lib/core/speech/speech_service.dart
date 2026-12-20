import 'dart:async';

import 'package:speech_to_text/speech_to_text.dart';

import 'russian_speech_parser.dart';

/// Короткий голосовой ввод на русском. На Linux распознавание недоступно.
class SpeechService {
  SpeechService({SpeechToText? speech}) : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;
  bool _ready = false;
  String? _russianLocale;

  bool get isAvailable => _ready;

  Future<bool> ensureReady() async {
    if (_ready) {
      return true;
    }
    try {
      _ready = await _speech.initialize();
      if (_ready) {
        _russianLocale = await _findRussianLocale();
      }
    } on Object {
      _ready = false;
    }
    return _ready;
  }

  /// Слушает одну фразу и возвращает распознанный текст.
  /// Для чисел берём вариант, из которого удалось прочитать больше значений.
  Future<String?> listenOnce({
    Duration listenFor = const Duration(seconds: 12),
  }) async {
    final ready = await ensureReady();
    if (!ready) {
      return null;
    }
    if (_speech.isListening) {
      await _speech.stop();
    }

    final completer = Completer<String?>();
    final candidates = <String>[];
    var lastWords = '';

    await _speech.listen(
      listenOptions: SpeechListenOptions(
        localeId: _russianLocale ?? 'ru_RU',
        listenFor: listenFor,
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        cancelOnError: false,
        listenMode: ListenMode.dictation,
        onDevice: false,
      ),
      onResult: (result) {
        final words = result.recognizedWords.trim();
        if (words.isNotEmpty) {
          lastWords = words;
          candidates.add(words);
        }
        if (result.finalResult && !completer.isCompleted) {
          completer.complete(_bestCandidate(candidates, lastWords));
        }
      },
    );

    // Если движок не прислал finalResult, берём лучший услышанный вариант.
    unawaited(
      Future<void>.delayed(listenFor + const Duration(seconds: 1), () async {
        if (!completer.isCompleted) {
          await _speech.stop();
          completer.complete(_bestCandidate(candidates, lastWords));
        }
      }),
    );

    return completer.future;
  }

  Future<void> stop() => _speech.stop();

  Future<String?> _findRussianLocale() async {
    try {
      final locales = await _speech.locales();
      for (final locale in locales) {
        final id = locale.localeId.toLowerCase().replaceAll('-', '_');
        if (id == 'ru_ru' || id.startsWith('ru_')) {
          return locale.localeId;
        }
      }
    } on Object {
      // Если список недоступен, остаёмся на ru_RU.
    }
    return 'ru_RU';
  }

  String? _bestCandidate(List<String> candidates, String fallback) {
    final pool = [
      for (final item in candidates)
        if (item.trim().isNotEmpty) item.trim(),
      if (fallback.trim().isNotEmpty) fallback.trim(),
    ];
    if (pool.isEmpty) {
      return null;
    }
    var best = pool.last;
    var bestCount = RussianSpeechParser.extractNumbers(best).length;
    for (final item in pool) {
      final count = RussianSpeechParser.extractNumbers(item).length;
      if (count > bestCount) {
        best = item;
        bestCount = count;
      }
    }
    return best;
  }
}
