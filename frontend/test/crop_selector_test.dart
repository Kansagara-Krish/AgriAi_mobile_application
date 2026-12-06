import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/components/crop_selector_dropdown.dart';
import 'package:frontend/l10n/app_localizations.dart';

void main() {
  testWidgets('CropSelectorDropdown opens rounded sheet, closes on X, and selects crop', (tester) async {
    String selected = 'Guava';

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: CropSelectorDropdown(
                  selectedCrop: selected,
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => selected = val);
                    }
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Open selector sheet
    await tester.tap(find.byType(CropSelectorDropdown));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);

    // Close via X button without changing selection
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.close_rounded), findsNothing);
    expect(selected, 'Guava');

    // Re-open and select Papaya
    await tester.tap(find.byType(CropSelectorDropdown));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Papaya'));
    await tester.pumpAndSettle();
    expect(selected, 'Papaya');
    expect(find.byIcon(Icons.close_rounded), findsNothing);
  });
}
