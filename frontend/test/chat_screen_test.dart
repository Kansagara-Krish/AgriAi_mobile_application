import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/l10n/app_localizations.dart';
import 'package:frontend/l10n/app_localizations_en.dart';
import 'package:frontend/providers/app_provider.dart';
import 'package:frontend/screens/chat_screen.dart';
import 'package:frontend/screens/registration_screen.dart';
import 'package:frontend/services/storage_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'chat screen explains when an authenticated connection is needed',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      await storage.init();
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
            home: const ChatScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(AppLocalizationsEn().chatTitle), findsOneWidget);
      expect(
        find.text(AppLocalizationsEn().chatConnectionRequired),
        findsOneWidget,
      );
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
      expect(find.text(AppLocalizationsEn().chatSignIn), findsOneWidget);
      expect(find.text(AppLocalizationsEn().chatCreateAccount), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text(AppLocalizationsEn().chatCreateAccount));
      await tester.pumpAndSettle();
      expect(find.byType(RegistrationScreen), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      provider.dispose();
    },
  );
}
