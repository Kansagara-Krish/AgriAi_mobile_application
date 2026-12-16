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
}
