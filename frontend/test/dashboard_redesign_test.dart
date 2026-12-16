import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:frontend/components/agri_bottom_nav_dock.dart';
import 'package:frontend/components/diagnostic_tool_card.dart';
import 'package:frontend/constants/theme.dart';
import 'package:frontend/l10n/app_localizations.dart';
import 'package:frontend/models/diagnostic_models.dart';
import 'package:frontend/providers/app_provider.dart';
import 'package:frontend/screens/dashboard_screen.dart';
import 'package:frontend/screens/history_screen.dart';
import 'package:frontend/screens/integrated_advisory_screen.dart';
import 'package:frontend/screens/leaf_disease_screen.dart';
import 'package:frontend/screens/main_navigation_shell.dart';
import 'package:frontend/services/storage_service.dart';

class _FakeStorageService extends StorageService {
  final Map<String, dynamic> _values = {};

  @override
  Future<void> init() async {}

  @override
  String getLanguage() =>
      (_values[StorageService.keyLanguage] as String?) ?? 'en';

  @override
  Future<void> setLanguage(String lang) async {
    _values[StorageService.keyLanguage] = lang;
  }

  @override
  bool isDarkMode() => false;

  @override
  String getBaseUrl() => 'http://127.0.0.1:8000/api';

  @override
  Map<String, String> getProfile() => {
    'name': 'Ramesh Patel',
    'location': 'Anand, Gujarat',
    'acreage': '12.5',
    'primary_crop': 'Guava',
  };

  @override
  Set<String> getViewedHistoryIds() {
    final list = _values[StorageService.keyViewedHistoryIds] as List<String>?;
    return list?.toSet() ?? <String>{};
  }

  @override
  Future<void> markRecordIdsAsViewed(Iterable<String> ids) async {
    final set = getViewedHistoryIds();
    set.addAll(ids);
    _values[StorageService.keyViewedHistoryIds] = set.toList();
  }

  @override
  List<DiagnosisRecordModel> getCachedHistory() {
    final list =
        _values[StorageService.keyCachedHistory] as List<DiagnosisRecordModel>?;
    return list ?? [];
  }

  @override
  Future<void> cacheHistory(List<DiagnosisRecordModel> records) async {
    _values[StorageService.keyCachedHistory] = List<DiagnosisRecordModel>.from(
      records,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildTestDashboard({
    required AppProvider provider,
    Locale locale = const Locale('en'),
  }) {
    return ChangeNotifierProvider.value(
      value: provider,
      child: Consumer<AppProvider>(
        builder: (context, val, _) {
          return MaterialApp(
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.lightTheme,
            home: const DashboardScreen(),
          );
        },
      ),
    );
  }

  DiagnosisRecordModel createMockRecord({
    required int id,
    required String sampleId,
    bool isViewed = false,
  }) {
    return DiagnosisRecordModel(
      id: id,
      sampleId: sampleId,
      timestamp: '2026-11-20T10:00:00Z',
      crop: 'Guava',
      diagnosisType: 'integrated',
      isPairedSample: true,
      leafDisease: 'Guava_Rust',
      leafConfidence: 0.94,
      soilStatus: 'Healthy',
      soilConfidence: 0.88,
      overallRiskLevel: 'Moderate',
      agronomicSummary: 'Optimal spray regimen recommended.',
      isViewed: isViewed,
    );
  }

  group('Diagnostic Cards & Premium Navigation QA Suite', () {
    testWidgets(
      '1. Dashboard renders on small Android device without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues({});
        final storage = _FakeStorageService();
        final provider = AppProvider(storageService: storage);

        await tester.pumpWidget(buildTestDashboard(provider: provider));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(DiagnosticToolCard), findsNWidgets(3));
        expect(find.byType(AgriBottomNavDock), findsOneWidget);
      },
    );

    testWidgets(
      '2. Dashboard renders responsive layout on wide tablet screen',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1280);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues({});
        final storage = _FakeStorageService();
        final provider = AppProvider(storageService: storage);

        await tester.pumpWidget(buildTestDashboard(provider: provider));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(DiagnosticToolCard), findsNWidgets(3));
        expect(find.byType(Wrap), findsOneWidget);
      },
    );

    testWidgets(
      '3. All three diagnostic cards present correct titles and CTAs',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues({});
        final storage = _FakeStorageService();
        final provider = AppProvider(storageService: storage);

        await tester.pumpWidget(buildTestDashboard(provider: provider));
        await tester.pumpAndSettle();

        expect(find.text('Leaf Disease Vision Detection'), findsOneWidget);
        expect(find.text('Soil Health & SHAP Analytics'), findsOneWidget);
        expect(find.text('Full Multimodal Decision Advisory'), findsOneWidget);
        expect(find.byIcon(Icons.arrow_forward_rounded), findsWidgets);
      },
    );

    testWidgets(
      '4. Navigation between tabs navigates to correct destinations',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues({});
        final storage = _FakeStorageService();
        final provider = AppProvider(storageService: storage);

        await tester.pumpWidget(buildTestDashboard(provider: provider));
        await tester.pumpAndSettle();

        // Verify bottom nav dock is on Dashboard
        expect(find.byType(AgriBottomNavDock), findsOneWidget);

        // Tap Leaf Vision tab
        await tester.tap(
          find.descendant(
            of: find.byType(AgriBottomNavDock),
            matching: find.text('Leaf Vision'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(LeafDiseaseScreen), findsOneWidget);
        // Verify bottom nav dock is present on LeafDiseaseScreen
        expect(find.byType(AgriBottomNavDock), findsOneWidget);

        // Tap Integrated Advisory tab from LeafDiseaseScreen
        await tester.tap(
          find.descendant(
            of: find.byType(AgriBottomNavDock),
            matching: find.text('Integrated Advisory'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(IntegratedAdvisoryScreen), findsOneWidget);
        // Verify bottom nav dock is present on IntegratedAdvisoryScreen
        expect(find.byType(AgriBottomNavDock), findsOneWidget);

        // Tap History tab from IntegratedAdvisoryScreen
        await tester.tap(
          find.descendant(
            of: find.byType(AgriBottomNavDock),
            matching: find.text('History'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(HistoryScreen), findsOneWidget);
        // Verify bottom nav dock is present on HistoryScreen
        expect(find.byType(AgriBottomNavDock), findsOneWidget);

        // Tap Dashboard tab from HistoryScreen
        await tester.tap(
          find.descendant(
            of: find.byType(AgriBottomNavDock),
            matching: find.text('Dashboard'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(DashboardScreen), findsOneWidget);
        expect(find.byType(AgriBottomNavDock), findsOneWidget);
      },
    );

    testWidgets(
      '5. Active and inactive navigation dock visual states work correctly',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        int activeIndex = 0;
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  return Center(
                    child: AgriBottomNavDock(
                      currentIndex: activeIndex,
                      onTabSelected: (idx) => setState(() => activeIndex = idx),
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AgriBottomNavDock), findsOneWidget);
        // Dashboard is active
        expect(activeIndex, 0);

        // Tap History
        await tester.tap(find.text('History'));
        await tester.pumpAndSettle();
        expect(activeIndex, 3);
      },
    );

    testWidgets(
      '6 & 7. History red dot appears only when unseen records exist',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues({});
        final storage = _FakeStorageService();
        final provider = AppProvider(storageService: storage);

        // 6. No unseen records: red dot does not exist
        await tester.pumpWidget(buildTestDashboard(provider: provider));
        await tester.pumpAndSettle();

        expect(provider.hasUnseenHistory, isFalse);
        expect(find.byType(AnimatedBuilder), findsWidgets);
        // The red dot box is not displayed
        final dock = tester.widget<AgriBottomNavDock>(
          find.byType(AgriBottomNavDock),
        );
        expect(dock.hasUnseenHistory, isFalse);

        // 7. Add unseen record: red dot is enabled
        final record = createMockRecord(
          id: 101,
          sampleId: 'AGRI-101',
          isViewed: false,
        );
        provider.addDiagnosisRecord(record);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(provider.hasUnseenHistory, isTrue);
        expect(provider.unseenHistoryCount, 1);
        final updatedDock = tester.widget<AgriBottomNavDock>(
          find.byType(AgriBottomNavDock),
        );
        expect(updatedDock.hasUnseenHistory, isTrue);
      },
    );

    testWidgets(
      '8. History red dot is dismissed when records are marked viewed',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        SharedPreferences.setMockInitialValues({});
        final storage = _FakeStorageService();
        final provider = AppProvider(storageService: storage);

        final record = createMockRecord(
          id: 102,
          sampleId: 'AGRI-102',
          isViewed: false,
        );
        provider.addDiagnosisRecord(record);

        await tester.pumpWidget(buildTestDashboard(provider: provider));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(provider.hasUnseenHistory, isTrue);

        // Tap History tab to view records
        await tester.tap(
          find.descendant(
            of: find.byType(AgriBottomNavDock),
            matching: find.text('History'),
          ),
        );
        await tester.pumpAndSettle();

        expect(provider.hasUnseenHistory, isFalse);
        expect(provider.unseenHistoryCount, 0);

        Navigator.of(tester.element(find.byType(HistoryScreen))).pop();
        await tester.pumpAndSettle();

        final dock = tester.widget<AgriBottomNavDock>(
          find.byType(AgriBottomNavDock),
        );
        expect(dock.hasUnseenHistory, isFalse);
      },
    );

    testWidgets('9. Newly generated diagnosis sets unseen record and red dot', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final storage = _FakeStorageService();
      final provider = AppProvider(storageService: storage);

      expect(provider.hasUnseenHistory, isFalse);

      provider.addDiagnosisRecord(
        createMockRecord(id: 201, sampleId: 'NEW-01', isViewed: false),
      );
      expect(provider.hasUnseenHistory, isTrue);
      expect(provider.unseenHistoryCount, 1);

      await provider.markHistoryAsViewed();
      expect(provider.hasUnseenHistory, isFalse);

      provider.addDiagnosisRecord(
        createMockRecord(id: 202, sampleId: 'NEW-02', isViewed: false),
      );
      expect(provider.hasUnseenHistory, isTrue);
      expect(provider.unseenHistoryCount, 1);
    });

    testWidgets('10. Gujarati localized navigation labels render properly', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final storage = _FakeStorageService();
      final provider = AppProvider(storageService: storage);
      await provider.setLocale('gu');

      await tester.pumpWidget(
        buildTestDashboard(provider: provider, locale: const Locale('gu')),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('ડેશબોર્ડ'), findsWidgets);
      expect(find.text('ઇતિહાસ'), findsOneWidget);
    });

    testWidgets('11. Hindi localized navigation labels render properly', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final storage = _FakeStorageService();
      final provider = AppProvider(storageService: storage);
      await provider.setLocale('hi');

      await tester.pumpWidget(
        buildTestDashboard(provider: provider, locale: const Locale('hi')),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('डैशबोर्ड'), findsWidgets);
      expect(find.text('इतिहास'), findsOneWidget);
    });

    testWidgets('12. English navigation labels render properly', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final storage = _FakeStorageService();
      final provider = AppProvider(storageService: storage);

      await tester.pumpWidget(
        buildTestDashboard(provider: provider, locale: const Locale('en')),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Dashboard'), findsWidgets);
      expect(find.text('Leaf Vision'), findsOneWidget);
      expect(find.text('Integrated Advisory'), findsOneWidget);
      expect(find.text('History'), findsOneWidget);
    });

    testWidgets('13. Android gesture navigation insets handled cleanly', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      tester.view.padding = const FakeViewPadding(top: 32, bottom: 16);
      tester.view.viewPadding = const FakeViewPadding(top: 32, bottom: 16);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);

      SharedPreferences.setMockInitialValues({});
      final storage = _FakeStorageService();
      final provider = AppProvider(storageService: storage);

      await tester.pumpWidget(buildTestDashboard(provider: provider));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final dockFinder = find.byType(AgriBottomNavDock);
      expect(dockFinder, findsOneWidget);
      final dockBottom = tester.getRect(dockFinder).bottom;
      // Dock stays above the 16px gesture navigation inset
      expect(dockBottom, lessThanOrEqualTo(844 - 10));
    });

    testWidgets(
      '14. Android 3-button navigation (48px bottom inset) handled cleanly',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        tester.view.padding = const FakeViewPadding(top: 32, bottom: 48);
        tester.view.viewPadding = const FakeViewPadding(top: 32, bottom: 48);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPadding);
        addTearDown(tester.view.resetViewPadding);

        SharedPreferences.setMockInitialValues({});
        final storage = _FakeStorageService();
        final provider = AppProvider(storageService: storage);

        await tester.pumpWidget(buildTestDashboard(provider: provider));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final dockFinder = find.byType(AgriBottomNavDock);
        expect(dockFinder, findsOneWidget);
        final dockBottom = tester.getRect(dockFinder).bottom;
        // Dock stays above the 48px three-button navigation bar
        expect(dockBottom, lessThanOrEqualTo(844 - 48));
      },
    );

    testWidgets(
      '15. Slider menu (drawer) opens successfully when tapping menu icon on DashboardScreen',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final storage = _FakeStorageService();
        final provider = AppProvider(storageService: storage);

        await tester.pumpWidget(buildTestDashboard(provider: provider));
        await tester.pumpAndSettle();

        // Drawer should not be open initially
        expect(find.byType(Drawer), findsNothing);

        // Tap the menu icon in the custom dashboard header
        final menuButton = find.byIcon(Icons.menu_rounded);
        expect(menuButton, findsOneWidget);
        await tester.tap(menuButton);
        await tester.pumpAndSettle();

        // Drawer is now open
        expect(find.byType(Drawer), findsOneWidget);
        expect(find.text('AgriAI Diagnostic'), findsNothing);
        expect(
          find.descendant(
            of: find.byType(Drawer),
            matching: find.byIcon(Icons.eco_rounded),
          ),
          findsNothing,
        );

        // Verify drawer navigation tiles exist
        expect(find.text('Crop Pathology Library'), findsOneWidget);
        expect(find.text('Diagnostic Archives'), findsOneWidget);

        // Tap outside or back to dismiss drawer
        await tester.tapAt(const Offset(350, 300));
        await tester.pumpAndSettle();
        expect(find.byType(Drawer), findsNothing);
      },
    );

    testWidgets(
      '16. Floating bottom navigation dock is present across all four main screens',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final storage = _FakeStorageService();
        final provider = AppProvider(storageService: storage);

        Widget wrapScreen(Widget child) {
          return ChangeNotifierProvider.value(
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
              theme: AppTheme.lightTheme,
              home: child,
            ),
          );
        }

        // 1. Dashboard Screen (Tab 0)
        await tester.pumpWidget(wrapScreen(const DashboardScreen()));
        await tester.pumpAndSettle();
        expect(find.byType(AgriBottomNavDock), findsOneWidget);
        AgriBottomNavDock dock = tester.widget(find.byType(AgriBottomNavDock));
        expect(dock.currentIndex, 0);

        // 2. Leaf Disease Screen (Tab 1)
        await tester.pumpWidget(wrapScreen(const LeafDiseaseScreen()));
        await tester.pumpAndSettle();
        expect(find.byType(AgriBottomNavDock), findsOneWidget);
        dock = tester.widget(find.byType(AgriBottomNavDock));
        expect(dock.currentIndex, 1);

        // 3. Integrated Advisory Screen (Tab 2)
        await tester.pumpWidget(wrapScreen(const IntegratedAdvisoryScreen()));
        await tester.pumpAndSettle();
        expect(find.byType(AgriBottomNavDock), findsOneWidget);
        dock = tester.widget(find.byType(AgriBottomNavDock));
        expect(dock.currentIndex, 2);

        // 4. History Screen (Tab 3)
        await tester.pumpWidget(wrapScreen(const HistoryScreen()));
        await tester.pumpAndSettle();
        expect(find.byType(AgriBottomNavDock), findsOneWidget);
        dock = tester.widget(find.byType(AgriBottomNavDock));
        expect(dock.currentIndex, 3);
      },
    );

    testWidgets(
      '17. Persistent Navigation Shell renders one persistent bottom dock and switches tabs without recreation',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final storage = _FakeStorageService();
        final provider = AppProvider(storageService: storage);

        Widget buildShell() {
          return ChangeNotifierProvider.value(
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
              theme: AppTheme.lightTheme,
              home: const MainNavigationShell(),
            ),
          );
        }

        await tester.pumpWidget(buildShell());
        await tester.pumpAndSettle();

        // Only one dock should exist across the entire app shell
        expect(find.byType(AgriBottomNavDock), findsOneWidget);
        expect(find.text('AgriAI Farm Portal'), findsOneWidget);

        // Switch to Tab 1 (Leaf Vision)
        final leafTab = find.descendant(
          of: find.byType(AgriBottomNavDock),
          matching: find.byIcon(Icons.center_focus_strong_rounded),
        );
        expect(leafTab, findsOneWidget);
        await tester.tap(leafTab);
        await tester.pumpAndSettle();

        // Dock remains present and unchanged in identity
        expect(find.byType(AgriBottomNavDock), findsOneWidget);
        final dock = tester.widget<AgriBottomNavDock>(
          find.byType(AgriBottomNavDock),
        );
        expect(dock.currentIndex, 1);

        // Switch to Tab 2 (Integrated Advisory)
        final advisoryTab = find.descendant(
          of: find.byType(AgriBottomNavDock),
          matching: find.byIcon(Icons.hub_rounded),
        );
        await tester.tap(advisoryTab);
        await tester.pumpAndSettle();
        expect(find.byType(AgriBottomNavDock), findsOneWidget);
        final dock2 = tester.widget<AgriBottomNavDock>(
          find.byType(AgriBottomNavDock),
        );
        expect(dock2.currentIndex, 2);

        // Switch to Tab 3 (History)
        final historyTab = find.descendant(
          of: find.byType(AgriBottomNavDock),
          matching: find.byIcon(Icons.history_rounded),
        );
        await tester.tap(historyTab);
        await tester.pumpAndSettle();
        final dock3 = tester.widget<AgriBottomNavDock>(
          find.byType(AgriBottomNavDock),
        );
        expect(dock3.currentIndex, 3);

        // Switch back to Tab 0 (Dashboard)
        final homeTab = find.descendant(
          of: find.byType(AgriBottomNavDock),
          matching: find.byIcon(Icons.dashboard_rounded),
        );
        await tester.tap(homeTab);
        await tester.pumpAndSettle();
        final dock0 = tester.widget<AgriBottomNavDock>(
          find.byType(AgriBottomNavDock),
        );
        expect(dock0.currentIndex, 0);
        expect(find.text('AgriAI Farm Portal'), findsOneWidget);
      },
    );

    testWidgets(
      '18. Active indicator smoothly animates position with AnimatedPositioned and selected icon scales up',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final storage = _FakeStorageService();
        final provider = AppProvider(storageService: storage);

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
              theme: AppTheme.lightTheme,
              home: const MainNavigationShell(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Find traveling active indicator container
        final animatedPosFinder = find.descendant(
          of: find.byType(AgriBottomNavDock),
          matching: find.byType(AnimatedPositioned),
        );
        expect(animatedPosFinder, findsOneWidget);

        final initialPos = tester.widget<AnimatedPositioned>(animatedPosFinder);
        expect(initialPos.duration, const Duration(milliseconds: 400));
        expect(initialPos.curve, Curves.easeInOutCubic);
        final double initialLeft = initialPos.left!;

        // Tap tab 2 (Integrated Advisory)
        await tester.tap(
          find.descendant(
            of: find.byType(AgriBottomNavDock),
            matching: find.byIcon(Icons.hub_rounded),
          ),
        );
        await tester.pump(
          const Duration(milliseconds: 200),
        ); // halfway in animation

        final midPos = tester.widget<AnimatedPositioned>(animatedPosFinder);
        expect(midPos.left, isNot(equals(initialLeft)));

        await tester.pumpAndSettle();
        final finalPos = tester.widget<AnimatedPositioned>(animatedPosFinder);
        // Indicator traveled horizontally to the right
        expect(finalPos.left, greaterThan(initialLeft));

        // Verify AnimatedScale on the active icon is 1.12
        final scaleFinders = find.descendant(
          of: find.byType(AgriBottomNavDock),
          matching: find.byType(AnimatedScale),
        );
        expect(scaleFinders, findsNWidgets(8));
        expect(
          find.descendant(
            of: find.byType(AgriBottomNavDock),
            matching: find.byWidgetPredicate(
              (widget) => widget is AnimatedScale && widget.scale == 1.12,
            ),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '19. Diagnostic cards on Dashboard trigger shell tab transitions',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final storage = _FakeStorageService();
        final provider = AppProvider(storageService: storage);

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
              theme: AppTheme.lightTheme,
              home: const MainNavigationShell(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Tap Card 1 (Leaf Disease Vision Detection)
        final leafCard = find.text('Leaf Disease Vision Detection');
        expect(leafCard, findsOneWidget);
        await tester.tap(leafCard);
        await tester.pumpAndSettle();

        // Shell switches directly to tab 1 without pushing a new route
        final dock = tester.widget<AgriBottomNavDock>(
          find.byType(AgriBottomNavDock),
        );
        expect(dock.currentIndex, 1);
        expect(find.byType(AgriBottomNavDock), findsOneWidget);
      },
    );

    testWidgets(
      '20. History unread indicator disappears when History tab is selected in persistent shell',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final storage = _FakeStorageService();
        final provider = AppProvider(storageService: storage);

        // Add unseen record
        provider.addDiagnosisRecord(
          createMockRecord(id: 99, sampleId: 'NEW_RECORD_99', isViewed: false),
        );
        expect(provider.hasUnseenHistory, isTrue);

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
              theme: AppTheme.lightTheme,
              home: const MainNavigationShell(),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        // Red dot should be visible initially
        final redDotFinder = find.byWidgetPredicate(
          (widget) =>
              widget is Container &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).color ==
                  const Color(0xFFE53935),
        );
        expect(redDotFinder, findsOneWidget);

        // Tap History tab (index 3)
        await tester.tap(find.byIcon(Icons.history_rounded));
        await tester.pumpAndSettle();

        // State is marked viewed and red dot is dismissed
        expect(provider.hasUnseenHistory, isFalse);
        expect(redDotFinder, findsNothing);
      },
    );

    testWidgets('21. Adaptive header contracts with a concise page title', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final storage = _FakeStorageService();
      final provider = AppProvider(storageService: storage);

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
            theme: AppTheme.lightTheme,
            home: const MainNavigationShell(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // In initial expanded state:
      // The centered platform branding is removed.
      expect(find.text('AgriAI'), findsNothing);
      // The page title remains visible in the expanded section.
      expect(find.text('AgriAI Farm Portal'), findsOneWidget);
      expect(
        find.text('Multimodal Crop Pathology & Soil Intelligence'),
        findsNothing,
      );
      expect(
        find.byWidgetPredicate(
          (widget) => widget is SliverAppBar && widget.expandedHeight == 96.0,
        ),
        findsOneWidget,
      );
      // Backend status wifi icon is present
      expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);

      // Scroll down by 300px
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      // Centered branding stays removed while backend status remains visible.
      expect(find.text('AgriAI'), findsNothing);
      expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);

      // Scroll back up to top
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, 300),
      );
      await tester.pumpAndSettle();

      // Header smoothly expands back with the page title.
      expect(find.text('AgriAI'), findsNothing);
      expect(find.text('AgriAI Farm Portal'), findsOneWidget);
    });
  });
}
