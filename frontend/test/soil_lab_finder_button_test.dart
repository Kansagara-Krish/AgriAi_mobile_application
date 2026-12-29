import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/components/soil_lab_finder_button.dart';
import 'package:frontend/l10n/app_localizations.dart';
import 'package:frontend/providers/app_provider.dart';
import 'package:frontend/services/storage_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('soil lab finder starts with the saved district filter', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    await storage.saveProfile({'district': 'Ahmedabad'});
    final provider = AppProvider(storageService: storage);
    addTearDown(provider.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppProvider>.value(
        value: provider,
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(floatingActionButton: SoilLabFinderButton()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Find soil lab'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Assistant Director of Agriculture Soil Testing Lab (STL Ahmedabad)',
      ),
      findsOneWidget,
    );
    expect(
      find.text('Soil Testing Laboratory (STL Gandhinagar)'),
      findsNothing,
    );
    expect(find.text('Ahmedabad'), findsWidgets);
  });
}
