import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/l10n/app_localizations.dart';
import 'package:frontend/l10n/app_localizations_en.dart';
import 'package:frontend/l10n/app_localizations_gu.dart';
import 'package:frontend/l10n/app_localizations_hi.dart';
import 'package:frontend/l10n/display_value_localizer.dart';
import 'package:frontend/models/diagnostic_models.dart';
import 'package:frontend/providers/app_provider.dart';
import 'package:frontend/screens/disease_result_screen.dart';
import 'package:frontend/screens/language_screen.dart';
import 'package:frontend/screens/soil_form_screen.dart';
import 'package:frontend/services/storage_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('ARB catalogs have matching unique keys and placeholders', () {
    final catalogDirectory = Directory('lib/l10n');
    final catalogs = {
      for (final locale in ['en', 'gu', 'hi'])
        locale: File('${catalogDirectory.path}/app_$locale.arb')
            .readAsStringSync(),
    };
    final decoded = {
      for (final entry in catalogs.entries)
        entry.key: jsonDecode(entry.value) as Map<String, dynamic>,
    };
    final keysByLocale = {
      for (final entry in decoded.entries)
        entry.key: entry.value.keys
            .where((key) => !key.startsWith('@') && key != '@@locale')
            .toSet(),
    };

    final englishKeys = keysByLocale['en']!;
    for (final entry in catalogs.entries) {
      final declaredKeys = RegExp(r'^  "([^"]+)"\s*:', multiLine: true)
          .allMatches(entry.value)
          .map((match) => match.group(1)!)
          .where((key) => !key.startsWith('@'))
          .toList();
      expect(
        declaredKeys.toSet().length,
        declaredKeys.length,
        reason: '${entry.key} catalog contains duplicate keys',
      );
      expect(keysByLocale[entry.key], englishKeys);
    }

    final placeholderPattern = RegExp(r'\{([A-Za-z][A-Za-z0-9_]*)\}');
    for (final key in englishKeys) {
      final englishMessage = decoded['en']![key];
      if (englishMessage is! String) continue;
      final placeholders = placeholderPattern
          .allMatches(englishMessage)
          .map((match) => match.group(1))
          .toSet();
      for (final locale in ['gu', 'hi']) {
        expect(
          placeholderPattern
              .allMatches(decoded[locale]![key] as String)
              .map((match) => match.group(1))
              .toSet(),
          placeholders,
          reason: '$locale.$key has inconsistent placeholders',
        );
      }
    }
  });

  test('every catalog entry is referenced by application source', () {
    final sourceFiles = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where(
          (file) =>
              file.path.endsWith('.dart') &&
              !file.uri.pathSegments.last.startsWith('app_localizations'),
        );
    final source = sourceFiles
        .map((file) => file.readAsStringSync())
        .join('\n');
    final english = jsonDecode(
      File('lib/l10n/app_en.arb').readAsStringSync(),
    ) as Map<String, dynamic>;
    final unusedKeys = english.keys
        .where(
          (key) =>
              !key.startsWith('@') &&
              key != '@@locale' &&
              !RegExp('\\b${RegExp.escape(key)}\\b').hasMatch(source),
        )
        .toList();

    expect(unusedKeys, isEmpty, reason: 'Remove or use unused ARB entries');
  });

  test(
    'model display values are localized without changing unknown values',
    () {
      final gujarati = AppLocalizationsGu();
      final hindi = AppLocalizationsHi();
      final english = AppLocalizationsEn();

      expect(localizedCrop('Guava', gujarati), 'જામફળ');
      expect(localizedRisk('Moderate', hindi), 'मध्यम');
      expect(
        localizedSoilStatus('Healthy', gujarati),
        gujarati.soilStatusHealthy,
      );
      expect(
        localizedDiagnosis('Guava_anthrecnose', gujarati),
        'જામફળ એન્થ્રેકનોઝ',
      );
      expect(
        localizedDiagnosis('Papaya_Anthracnose _ Cercospora', hindi),
        'पपीता एन्थ्रेक्नोज़ / सर्कोस्पोरा',
      );
      expect(localizedDiagnosis('NewModelLabel', english), 'NewModelLabel');
    },
  );

  test('all CNN class labels have localized Gujarati and Hindi displays', () {
    final metadata = jsonDecode(
      File('../backend/trained_models/cnn/efficientnetb0_metadata.json')
          .readAsStringSync(),
    ) as Map<String, dynamic>;
    final classNames = (metadata['class_names'] as List<dynamic>)
        .cast<String>();

    expect(classNames, hasLength(40));
    for (final className in classNames) {
      expect(
        localizedDiagnosis(className, AppLocalizationsGu()),
        isNot(className.replaceAll('_', ' ')),
        reason: 'Untranslated Gujarati class: $className',
      );
      expect(
        localizedDiagnosis(className, AppLocalizationsHi()),
        isNot(className.replaceAll('_', ' ')),
        reason: 'Untranslated Hindi class: $className',
      );
    }
  });

  testWidgets('locale selection rebuilds routes and persists on the device', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final provider = AppProvider(storageService: storage);
    final navigatorKey = GlobalKey<NavigatorState>();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: Consumer<AppProvider>(
          builder: (context, value, _) => MaterialApp(
            navigatorKey: navigatorKey,
            locale: value.currentLocale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const SoilFormScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppLocalizationsEn().soilScreenTitle), findsOneWidget);

    navigatorKey.currentState!.push<void>(
      MaterialPageRoute<void>(builder: (_) => const LanguageScreen()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppLocalizationsEn().langGujarati));
    await tester.pumpAndSettle();
    expect(find.text(AppLocalizationsGu().languageChooseTitle), findsOneWidget);

    navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
    expect(find.text(AppLocalizationsGu().soilScreenTitle), findsOneWidget);

    final restoredStorage = StorageService();
    await restoredStorage.init();
    expect(restoredStorage.getLanguage(), 'gu');

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });

  for (final locale in ['gu', 'hi']) {
    testWidgets('$locale disease results remain readable on a narrow phone', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      await storage.init();
      final provider = AppProvider(storageService: storage);
      await provider.setLocale(locale);
      final result = LeafPredictionResult(
        crop: 'Papaya',
        predictedClass: 'Papaya_Anthracnose _ Cercospora',
        confidence: 91.2,
        top3Predictions: [
          TopPrediction(
            cropClass: 'Papaya_Anthracnose _ Cercospora',
            confidence: 91.2,
          ),
          TopPrediction(
            cropClass: 'Papaya_Bacterial Leaf Spot',
            confidence: 6.1,
          ),
          TopPrediction(cropClass: 'Papaya_Mosaic', confidence: 2.7),
        ],
      );

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: Consumer<AppProvider>(
            builder: (context, value, _) => MaterialApp(
              locale: value.currentLocale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: DiseaseResultScreen(result: result),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.text(
          locale == 'gu'
              ? AppLocalizationsGu().diseaseResultTitleScreen
              : AppLocalizationsHi().diseaseResultTitleScreen,
        ),
        findsOneWidget,
      );

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -350),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      provider.dispose();
    });
  }
}
