import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/services/speech_locale.dart';

void main() {
  test('uses the matching Gujarati recognizer locale when available', () {
    expect(speechLocaleIdForLanguage('gu', ['en_US', 'gu_IN']), 'gu_IN');
  });

  test('does not fall back to device English when Gujarati is not listed', () {
    expect(speechLocaleIdForLanguage('gu', ['en_US']), 'gu_IN');
  });

  test('uses Hindi for a Hindi app language', () {
    expect(speechLocaleIdForLanguage('hi', ['en_US']), 'hi_IN');
  });

  test('prefers the requested regional locale over a language-only locale', () {
    expect(speechLocaleIdForLanguage('gu', ['gu', 'gu-IN']), 'gu-IN');
  });

  test(
    'accepts Gujarati and Hindi language names and three-letter aliases',
    () {
      expect(speechLocaleIdForLanguage('Gujarati', ['gu-IN']), 'gu-IN');
      expect(speechLocaleIdForLanguage('guj', ['guj-IN']), 'guj-IN');
      expect(speechLocaleIdForLanguage('Hindi', ['hi-IN']), 'hi-IN');
      expect(speechLocaleIdForLanguage('hin', ['hin-IN']), 'hin-IN');
    },
  );

  test('selects regional locale IDs reported with underscores', () {
    expect(speechLocaleIdForLanguage('gu', ['en_US', 'gu_IN']), 'gu_IN');
    expect(speechLocaleIdForLanguage('hi', ['en_US', 'hi_IN']), 'hi_IN');
  });
}
