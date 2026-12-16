import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/components/whatsapp_report_button.dart';
import 'package:frontend/l10n/app_localizations.dart';
import 'package:frontend/providers/app_provider.dart';
import 'package:frontend/screens/forgot_password_screen.dart';
import 'package:frontend/screens/login_screen.dart';
import 'package:frontend/screens/registration_screen.dart';
import 'package:frontend/screens/settings_screen.dart';
import 'package:frontend/services/api_service.dart';
import 'package:frontend/services/auth_service.dart';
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

  testWidgets('login screen validates empty and malformed email locally', (
    tester,
  ) async {
    final provider = await createProvider();
    await tester.pumpWidget(appWithProvider(provider, const LoginScreen()));

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your email address.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'not-an-email');
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a valid email address.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);
  });

  testWidgets('login opens connection settings before authentication', (
    tester,
  ) async {
    final provider = await createProvider();
    await tester.pumpWidget(appWithProvider(provider, const LoginScreen()));

    expect(find.text('Continue with offline demo'), findsNothing);
    await tester.tap(find.byTooltip('System Settings & Connection'));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('Backend Server Base URL'), findsOneWidget);
    expect(provider.isAuthenticated, isFalse);

    await tester.enterText(find.byType(TextField).first, 'not a server URL');
    await tester.ensureVisible(find.text('Save & Test Connection'));
    await tester.tap(find.text('Save & Test Connection'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Enter a valid server URL. HTTP is allowed only for local/private hosts; use HTTPS for public servers.',
      ),
      findsOneWidget,
    );
    expect(provider.baseUrl, 'http://10.0.2.2:8000/api');
  });

  testWidgets(
    'switching language updates login labels and carries into registration',
    (tester) async {
      final provider = await createProvider();
      await tester.pumpWidget(appWithProvider(provider, const LoginScreen()));

      expect(find.text('Welcome to AgriAI'), findsOneWidget);
      await tester.tap(find.byTooltip('System Settings & Connection'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Application Language'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ગુજરાતી (Gujarati)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ખાતરી કરો અને આગળ વધો'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.text('AgriAI માં આપનું સ્વાગત છે'), findsOneWidget);
      expect(find.text('ઇમેઇલ સરનામું'), findsOneWidget);

      await tester.ensureVisible(find.text('ખાતું બનાવો'));
      await tester.tap(find.text('ખાતું બનાવો'));
      await tester.pumpAndSettle();
      expect(find.byType(RegistrationScreen), findsOneWidget);
      expect(find.text('તમારું ખાતું બનાવો'), findsOneWidget);
    },
  );

  testWidgets('Hindi locale changes login labels without restarting', (
    tester,
  ) async {
    final provider = await createProvider();
    await tester.pumpWidget(appWithProvider(provider, const LoginScreen()));

    await provider.setLocale('hi');
    await tester.pumpAndSettle();
    expect(find.text('AgriAI में आपका स्वागत है'), findsOneWidget);
    expect(find.text('ईमेल पता'), findsOneWidget);
    expect(find.text('पासवर्ड'), findsOneWidget);
    expect(find.text('मुझे याद रखें'), findsOneWidget);

    final restoredStorage = StorageService();
    await restoredStorage.init();
    expect(restoredStorage.getLanguage(), 'hi');
  });

  testWidgets(
    'password visibility toggle works with localized accessible label',
    (tester) async {
      final provider = await createProvider();
      await tester.pumpWidget(appWithProvider(provider, const LoginScreen()));
      final passwordField = tester.widget<EditableText>(
        find.byType(EditableText).last,
      );
      expect(passwordField.obscureText, isTrue);

      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      final visiblePasswordField = tester.widget<EditableText>(
        find.byType(EditableText).last,
      );
      expect(visiblePasswordField.obscureText, isFalse);
      expect(find.byTooltip('Hide password'), findsOneWidget);
    },
  );

  testWidgets('registration validates password confirmation', (tester) async {
    final provider = await createProvider();
    await tester.pumpWidget(
      appWithProvider(provider, const RegistrationScreen()),
    );
    final passwordFields = find.byType(TextFormField);
    await tester.enterText(passwordFields.at(3), 'SecurePass123');
    await tester.enterText(passwordFields.at(4), 'DifferentPass123');
    await tester.drag(find.byType(ListView), const Offset(0, -1200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match.'), findsOneWidget);
  });

  testWidgets(
    'registration screen shows required fields and default Gujarat state',
    (tester) async {
      final provider = await createProvider();
      await tester.pumpWidget(
        appWithProvider(provider, const RegistrationScreen()),
      );

      expect(find.text('Full name'), findsOneWidget);
      expect(find.text('Email address'), findsOneWidget);
      expect(find.text('Mobile number'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(
        tester
            .widgetList<TextFormField>(find.byType(TextFormField))
            .any((field) => field.controller?.text == 'Gujarat'),
        isTrue,
      );
      expect(
        tester
            .widgetList<TextFormField>(find.byType(TextFormField))
            .any((field) => field.controller?.text == 'India'),
        isTrue,
      );
    },
  );

  test(
    'login loading state prevents duplicate authentication requests',
    () async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      await storage.init();
      final delayedAuth = _DelayedAuthService(
        apiService: ApiService(baseUrl: storage.getBaseUrl()),
      );
      final provider = AppProvider(
        storageService: storage,
        authService: delayedAuth,
      );

      final firstRequest = provider.login(
        email: 'farmer@example.com',
        password: 'SecurePass123',
        rememberMe: false,
      );
      expect(provider.isAuthenticating, isTrue);
      await provider.login(
        email: 'farmer@example.com',
        password: 'SecurePass123',
        rememberMe: false,
      );
      expect(delayedAuth.loginCount, 1);

      delayedAuth.completer.complete({'id': 1, 'full_name': 'Test Farmer'});
      await firstRequest;
      expect(provider.isAuthenticating, isFalse);
      expect(provider.isAuthenticated, isTrue);
    },
  );

  test(
    'legacy offline demo profile is removed during storage initialization',
    () async {
      SharedPreferences.setMockInitialValues({
        'offline_demo_user': '{"email":"demo@example.com"}',
      });
      final storage = StorageService();
      await storage.init();
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.containsKey('offline_demo_user'), isFalse);
    },
  );

  testWidgets('WhatsApp report button requires confirmation before sending PDF', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final fakeApi = _FakeWhatsAppApiService(baseUrl: storage.getBaseUrl());
    final fakeAuth = _DelayedAuthService(apiService: fakeApi);
    final provider = AppProvider(
      storageService: storage,
      authService: fakeAuth,
    );
    final loginFuture = provider.login(
      email: 'farmer@example.com',
      password: 'SecurePass123',
      rememberMe: false,
    );
    fakeAuth.completer.complete({
      'id': 1,
      'full_name': 'Test Farmer',
      'email': 'farmer@example.com',
      'mobile_number': '919876543210',
      'whatsapp_opt_in': true,
    });
    await loginFuture;

    await tester.pumpWidget(
      appWithProvider(
        provider,
        const Scaffold(
          body: WhatsAppReportButton(sampleId: 'SMP-1234', crop: 'Guava'),
        ),
      ),
    );

    await tester.tap(find.text('Send report on WhatsApp'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.textContaining('919876543210'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(fakeApi.whatsappSampleIds, isEmpty);

    await tester.tap(find.text('Send report on WhatsApp'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send report on WhatsApp').last);
    await tester.pumpAndSettle();
    expect(fakeApi.whatsappSampleIds, ['SMP-1234']);
  });

  testWidgets(
    'forgot password screen verifies email code before showing new password fields',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final storage = StorageService();
      await storage.init();
      final fakeAuth = _FakeResetAuthService(
        apiService: ApiService(baseUrl: storage.getBaseUrl()),
      );
      final provider = AppProvider(
        storageService: storage,
        authService: fakeAuth,
      );

      await tester.pumpWidget(
        appWithProvider(provider, const ForgotPasswordScreen()),
      );

      await tester.enterText(
        find.byType(TextFormField).first,
        'farmer@example.com',
      );
      await tester.tap(find.text('Request password reset'));
      await tester.pumpAndSettle();

      expect(find.text('Verify Code'), findsOneWidget);
      expect(find.text('Confirm password'), findsNothing);

      await tester.enterText(find.byType(TextFormField).at(1), '12345678');
      await tester.tap(find.text('Verify Code'));
      await tester.pumpAndSettle();

      expect(fakeAuth.verifiedCodes, ['12345678']);
      expect(find.text('Confirm password'), findsOneWidget);
      expect(find.text('Reset password'), findsWidgets);
    },
  );
}

class _FakeWhatsAppApiService extends ApiService {
  _FakeWhatsAppApiService({required super.baseUrl});

  final List<String> whatsappSampleIds = [];

  @override
  Future<void> sendMyReportOnWhatsApp(String recordId) async {
    whatsappSampleIds.add(recordId);
  }
}

class _FakeResetAuthService extends AuthService {
  _FakeResetAuthService({required super.apiService});

  final List<String> verifiedCodes = [];

  @override
  Future<Map<String, dynamic>> requestPasswordReset(String email) async {
    return {'message': 'sent'};
  }

  @override
  Future<void> verifyResetCode({
    required String email,
    required String code,
  }) async {
    verifiedCodes.add(code);
  }
}

class _DelayedAuthService extends AuthService {
  _DelayedAuthService({required super.apiService});

  final completer = Completer<Map<String, dynamic>>();
  int loginCount = 0;

  @override
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) {
    loginCount++;
    return completer.future;
  }
}
