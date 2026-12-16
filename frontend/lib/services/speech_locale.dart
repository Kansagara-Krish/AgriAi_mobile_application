String speechLocaleIdForLanguage(
  String languageCode,
  Iterable<String> availableLocaleIds,
) {
  final language = languageCode.trim().toLowerCase().split(RegExp('[-_]')).first;
  final preferredLocale = switch (language) {
    'gu' => 'gu_IN',
    'hi' => 'hi_IN',
    _ => 'en_US',
  };
  final preferredTag = preferredLocale.replaceAll('_', '-').toLowerCase();

  for (final localeId in availableLocaleIds) {
    if (localeId.replaceAll('_', '-').toLowerCase() == preferredTag) {
      return localeId;
    }
  }
  for (final localeId in availableLocaleIds) {
    final normalizedId = localeId.replaceAll('_', '-').toLowerCase();
    if (normalizedId == language || normalizedId.startsWith('$language-')) {
      return localeId;
    }
  }
  return preferredLocale;
}
