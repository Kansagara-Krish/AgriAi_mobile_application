import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:frontend/components/agri_bottom_nav_dock.dart';
import 'package:frontend/components/agri_confirm_dialog.dart';
import 'package:frontend/components/agri_adaptive_header.dart';
import 'package:frontend/components/diagnostic_tool_card.dart';
import 'package:frontend/constants/theme.dart';
import 'package:frontend/l10n/app_localizations.dart';
import 'package:frontend/providers/app_provider.dart';
import 'package:frontend/screens/dashboard_screen.dart';
import 'package:frontend/services/storage_service.dart';

class _DarkTestStorageService extends StorageService {
  @override
  Future<void> init() async {}

  @override
  String getLanguage() => 'en';

  @override
  bool isDarkMode() => true;

  @override
  String getBaseUrl() => 'http://127.0.0.1:8000/api';

  @override
  Map<String, String> getProfile() => {
    'name': 'Ramesh Patel',
    'location': 'Anand, Gujarat',
    'acreage': '12.5',
    'primary_crop': 'Guava',
  };
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'Dashboard, cards, and dock use dark surfaces and readable text in darkTheme',
    (tester) async {
      final provider = AppProvider(storageService: _DarkTestStorageService());

      await tester.pumpWidget(
        ChangeNotifierProvider<AppProvider>.value(
          value: provider,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.dark,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('en')],
            home: Scaffold(
              body: const DashboardScreen(),
              bottomNavigationBar: AgriBottomNavDock(
                currentIndex: 0,
                onTabSelected: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(DashboardScreen));
      final expectedTextPrimary = AppTheme.textPrimary(context);
      final expectedSurfaceCard = AppTheme.surfaceCard(context);
      final theme = Theme.of(context);

      expect(theme.scaffoldBackgroundColor, AppTheme.darkBackground);
      expect(theme.colorScheme.surface, AppTheme.darkSurface);
      expect(theme.colorScheme.primary, AppTheme.darkAccent);
      expect(
        tester.widget<SliverAppBar>(find.byType(SliverAppBar)).backgroundColor,
        AppTheme.darkSurface,
      );

      final toolsHeader = tester.widget<Text>(find.text('Diagnostic AI Tools'));
      expect(toolsHeader.style?.color, equals(expectedTextPrimary));
      expect(
        toolsHeader.style?.color,
        isNot(equals(AppTheme.primaryDarkGreen)),
      );

      final chatHeader = tester.widget<Text>(find.text('Chat with AgriAI'));
      expect(chatHeader.style?.color, equals(expectedTextPrimary));

      final toolCardContainers = tester.widgetList<Container>(
        find.descendant(
          of: find.byType(DiagnosticToolCard).first,
          matching: find.byType(Container),
        ),
      );
      final hasDarkCardDecoration = toolCardContainers.any((c) {
        final dec = c.decoration;
        return dec is BoxDecoration && dec.color == expectedSurfaceCard;
      });
      expect(hasDarkCardDecoration, isTrue);

      final dockContainers = tester.widgetList<Container>(
        find.descendant(
          of: find.byType(AgriBottomNavDock),
          matching: find.byType(Container),
        ),
      );
      final hasDarkDockDecoration = dockContainers.any((c) {
        final dec = c.decoration;
        return dec is BoxDecoration && dec.color == expectedSurfaceCard;
      });
      expect(hasDarkDockDecoration, isTrue);
    },
  );

  testWidgets('Centered brand remains hidden across supported locales', (
    tester,
  ) async {
    final provider = AppProvider(storageService: _DarkTestStorageService());
    const locales = [Locale('en'), Locale('gu'), Locale('hi')];

    for (final locale in locales) {
      await tester.pumpWidget(
        ChangeNotifierProvider<AppProvider>.value(
          value: provider,
          child: MaterialApp(
            locale: locale,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.dark,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: CustomScrollView(
                slivers: [
                  AgriAdaptiveSliverHeader(title: 'Dashboard'),
                  const SliverToBoxAdapter(child: SizedBox(height: 800)),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('AgriAI'), findsNothing);
      expect(find.text('એગ્રીએઆઈ'), findsNothing);
      expect(find.text('एग्रीएआई'), findsNothing);
    }
  });

  testWidgets(
    'AgriConfirmDialog uses dark surface and readable text in darkTheme',
    (tester) async {
      late BuildContext dialogTestContext;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.dark,
          home: Builder(
            builder: (context) {
              dialogTestContext = context;
              return Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      AgriConfirmDialog.show(
                        context,
                        title: 'Delete Chat?',
                        message: 'This action cannot be undone.',
                        confirmLabel: 'Delete',
                        cancelLabel: 'Cancel',
                        isDestructive: true,
                      );
                    },
                    child: const Text('Open'),
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final titleWidget = tester.widget<Text>(find.text('Delete Chat?'));
      expect(
        titleWidget.style?.color,
        equals(AppTheme.textPrimary(dialogTestContext)),
      );

      final msgWidget = tester.widget<Text>(
        find.text('This action cannot be undone.'),
      );
      expect(
        msgWidget.style?.color,
        equals(AppTheme.textSecondary(dialogTestContext)),
      );
    },
  );
}
