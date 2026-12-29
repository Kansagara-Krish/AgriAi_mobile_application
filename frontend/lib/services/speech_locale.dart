String speechLocaleIdForLanguage(
  String languageCode,
  Iterable<String> availableLocaleIds,
) {
  final rawLanguage = languageCode
      .trim()
      .toLowerCase()
      .split(RegExp('[-_]'))
      .first;
  final language = switch (rawLanguage) {
    'gu' || 'guj' || 'gujarati' => 'gu',
    'hi' || 'hin' || 'hindi' => 'hi',
    'en' || 'eng' || 'english' => 'en',
    _ => rawLanguage,
  };
  final preferredLocales = switch (language) {
    'gu' => ['gu-IN', 'gu', 'guj-IN', 'guj'],
    'hi' => ['hi-IN', 'hi', 'hin-IN', 'hin'],
    _ => ['en-US', 'en-IN', 'en'],
  };
  final available = availableLocaleIds.toList(growable: false);
  String normalize(String value) => value.replaceAll('_', '-').toLowerCase();

  for (final preferred in preferredLocales) {
    final exact = available.where(
      (localeId) => normalize(localeId) == normalize(preferred),
    );
    if (exact.isNotEmpty) return exact.first;
  }

  final languageAliases = switch (language) {
    'gu' => ['gu', 'guj'],
    'hi' => ['hi', 'hin'],
    _ => [language],
  };
  for (final localeId in available) {
    final normalizedId = normalize(localeId);
    if (languageAliases.any(
      (alias) => normalizedId == alias || normalizedId.startsWith('$alias-'),
    )) {
      return localeId;
    }
  }

  return preferredLocales.first.replaceAll('-', '_');
}
