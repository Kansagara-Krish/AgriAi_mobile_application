import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/l10n/app_localizations.dart';
import 'package:frontend/providers/app_provider.dart';
import 'package:frontend/screens/integrated_advisory_screen.dart';
import 'package:frontend/screens/soil_form_screen.dart';
import 'package:frontend/services/storage_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<AppProvider> createProvider() async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    return AppProvider(storageService: storage);
  }

  Widget appWithProvider(AppProvider provider, Widget home) {
    return ChangeNotifierProvider.value(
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
          home: home,
        ),
      ),
    );
  }

  for (final screen in <(String, Widget Function())>[
    ('soil health form', () => const SoilFormScreen()),
    ('integrated advisory', () => const IntegratedAdvisoryScreen()),
  ]) {
    for (final locale in ['en', 'gu', 'hi']) {
      testWidgets('$locale ${screen.$1} fits on a narrow phone', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final provider = await createProvider();
        await provider.setLocale(locale);
        await tester.pumpWidget(appWithProvider(provider, screen.$2()));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(SingleChildScrollView), findsWidgets);
        if (screen.$1 == 'soil health form') {
          expect(find.byType(TextFormField), findsNWidgets(19));
        }

        final scrollable = find.byType(SingleChildScrollView).first;
        await tester.drag(scrollable, const Offset(0, -320));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        provider.dispose();
      });
    }
  }
}
