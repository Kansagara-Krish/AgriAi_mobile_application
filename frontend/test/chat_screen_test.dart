import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/l10n/app_localizations.dart';
import 'package:frontend/l10n/app_localizations_en.dart';
import 'package:frontend/providers/app_provider.dart';
import 'package:frontend/screens/chat_screen.dart';
import 'package:frontend/screens/registration_screen.dart';
import 'package:frontend/services/api_service.dart';
import 'package:frontend/services/storage_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeChatApiService extends ApiService {
  _FakeChatApiService({required this.replyText});
  final String replyText;

  @override
  Future<bool> checkHealth() async => true;

  @override
  Future<Map<String, dynamic>> sendChatMessage({
    required String message,
    String? conversationId,
    String? diagnosisId,
    List<String>? diagnosisIds,
    List<String>? imagesBase64,
    String language = 'en',
  }) async {
    return {
      'conversation_id': 'conv_1',
      'answer': replyText,
      'language': language,
      'sources': [
        {'document_name': 'guava_disease_soil_fertilizer_guide.pdf', 'page': 1},
      ],
      'warnings': const <String>[],
    };
  }
}

void main() {
  testWidgets(
    'chat composer adapts to a narrow screen and disables empty send',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final storage = StorageService();
      await storage.init();
      final provider = AppProvider(storageService: storage);
      provider.apiService.authToken = 'test-token';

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

      expect(
        find.text(AppLocalizationsEn().chatWelcomeGreeting),
        findsOneWidget,
      );
      expect(find.byType(TextField), findsOneWidget);
      final inputField = tester.widget<TextField>(find.byType(TextField));
      expect(inputField.minLines, 1);
      expect(inputField.maxLines, 2);
      expect(inputField.decoration?.hintMaxLines, 1);
      final sendButton = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(sendButton.onPressed, isNull);
      expect(tester.takeException(), isNull);

      await tester.enterText(find.byType(TextField), 'What should I grow?');
      await tester.pump();
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull,
      );
      expect(tester.takeException(), isNull);

      await tester.tap(
        find.byTooltip(AppLocalizationsEn().chatNewConversation),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(AppLocalizationsEn().chatWelcomeGreeting),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      provider.dispose();
    },
  );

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

      expect(
        find.text(AppLocalizationsEn().chatWelcomeGreeting),
        findsOneWidget,
      );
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

  testWidgets('new chat greeting follows the selected Hindi language', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final provider = AppProvider(storageService: storage);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          locale: const Locale('hi'),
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

    expect(
      find.text(
        'नमस्ते! AgriAI चैट में आपका स्वागत है। आज मैं आपकी कैसे मदद कर सकता हूँ?',
      ),
      findsOneWidget,
    );
    expect(find.byType(TextField), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });

  testWidgets('assistant markdown reply renders without ErrorWidget', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final storage = StorageService();
    await storage.init();
    final fakeApi = _FakeChatApiService(
      replyText: '''
**Result:** The scan found **guava anthracnose** with 99.91% confidence; the risk is marked **High**.
**What it means:** Dark brown-to-black spots fit this fungal disease.
**Next step:** Remove infected leaves and improve airflow.
''',
    );
    fakeApi.authToken = 'test-token';
    final provider = AppProvider(storageService: storage, apiService: fakeApi);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          locale: const Locale('hi'),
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

    await tester.enterText(find.byType(TextField), 'एक्सप्लेन इन ए सिंपल टर्म');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(ErrorWidget), findsNothing);
    final renderedReply = tester
        .widgetList<RichText>(find.byType(RichText))
        .map((widget) => widget.text.toPlainText())
        .join('\n');
    expect(renderedReply, contains('Result:'));
    expect(renderedReply, contains('What it means:'));
    expect(renderedReply, contains('Next step:'));
    expect(renderedReply, isNot(contains('**')));
    expect(find.text(AppLocalizationsEn().chatSources), findsNothing);
    expect(find.text('guava_disease_soil_fertilizer_guide.pdf'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });
}
