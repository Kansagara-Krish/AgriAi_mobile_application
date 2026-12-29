import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/components/gradcam_viewer.dart';
import 'package:frontend/l10n/app_localizations.dart';
import 'package:frontend/l10n/app_localizations_en.dart';
import 'package:frontend/models/diagnostic_models.dart';
import 'package:frontend/providers/app_provider.dart';
import 'package:frontend/screens/history_screen.dart';
import 'package:frontend/screens/history_details_screen.dart';
import 'package:frontend/services/api_service.dart';
import 'package:frontend/services/storage_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _OfflineApiService extends ApiService {
  _OfflineApiService() : super(baseUrl: 'https://example.test/api');

  @override
  Future<bool> checkHealth() async => false;
}

class _HistoryApiService extends _OfflineApiService {
  int renameCalls = 0;

  @override
  Future<List<DiagnosisRecordModel>> getHistory({
    int skip = 0,
    int limit = 50,
    String? crop,
  }) async => [_record()];

  @override
  Future<bool> markAllHistoryViewed() async => true;

  @override
  Future<DiagnosisRecordModel?> renameHistoryRecord(
    String recordId,
    String customName,
  ) async {
    renameCalls++;
    return null;
  }
}

DiagnosisRecordModel _record() => DiagnosisRecordModel(
  id: 1,
  sampleId: 'SMP-PRIVATE-1234',
  timestamp: '2026-12-09T10:00:00Z',
  crop: 'Guava',
  diagnosisType: 'leaf_only',
  isPairedSample: false,
  leafDisease: 'Anthracnose',
  imageFilename: 'captured-leaf.jpg',
  gradcamFilename: 'gradcam-leaf.png',
);

void main() {
  test('cached records retain captured image and Grad-CAM filenames', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    await storage.cacheHistory([_record()]);

    final cached = storage.getCachedHistory().single;

    expect(cached.imageFilename, 'captured-leaf.jpg');
    expect(cached.gradcamFilename, 'gradcam-leaf.png');
    expect(cached.copyWith(isViewed: true).imageFilename, 'captured-leaf.jpg');
  });

  testWidgets('record details hide sample ID and show both diagnostic images', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final provider = AppProvider(
      storageService: storage,
      apiService: _OfflineApiService(),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: HistoryDetailsScreen(record: _record()),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('SMP-PRIVATE-1234'), findsNothing);
    expect(find.text('Guava'), findsWidgets);
    expect(find.byType(GradCamViewer), findsOneWidget);
    expect(find.text(AppLocalizationsEn().gradcamOriginal), findsWidgets);
    expect(find.text(AppLocalizationsEn().gradcamOnly), findsWidgets);
    await tester.tap(find.text(AppLocalizationsEn().gradcamCompare));
    await tester.pumpAndSettle();
    final comparisonImages = tester.widgetList<Image>(find.byType(Image));
    expect(comparisonImages, hasLength(2));
    expect(
      comparisonImages.every((image) => image.fit == BoxFit.cover),
      isTrue,
    );
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });

  testWidgets('cancelling a history rename closes safely without saving', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final api = _HistoryApiService();
    final provider = AppProvider(storageService: storage, apiService: api);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const HistoryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Rename test').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(api.renameCalls, 0);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });
}
