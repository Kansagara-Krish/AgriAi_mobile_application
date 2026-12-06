import 'tts_service_io.dart' if (dart.library.js_interop) 'tts_service_web.dart';

class TtsService {
  static String localeTagForCode(String langCode) {
    return switch (langCode) {
      'hi' => 'hi-IN',
      'gu' => 'gu-IN',
      _ => 'en-IN',
    };
  }

  static Future<bool> speak(String text, {String languageCode = 'en'}) {
    return platformSpeak(text, localeTagForCode(languageCode));
  }

  static Future<void> stop() {
    return platformStop();
  }
}
