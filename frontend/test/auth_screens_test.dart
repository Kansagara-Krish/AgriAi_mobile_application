import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/l10n/app_localizations.dart';
import 'package:frontend/providers/app_provider.dart';
import 'package:frontend/screens/login_screen.dart';
import 'package:frontend/screens/registration_screen.dart';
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

  testWidgets('offline demo opens dashboard without backend authentication', (
    tester,
  ) async {
    final provider = await createProvider();
    await tester.pumpWidget(appWithProvider(provider, const LoginScreen()));

    await tester.tap(find.text('Continue with offline demo'));
    await tester.pumpAndSettle();

    expect(provider.isAuthenticated, isTrue);
    expect(provider.isOfflineDemoSession, isTrue);
    expect(find.text('AgriAI Farm Portal'), findsOneWidget);
  });

  testWidgets(
    'switching language updates login labels and carries into registration',
    (tester) async {
      final provider = await createProvider();
      await tester.pumpWidget(appWithProvider(provider, const LoginScreen()));

      expect(find.text('Welcome to AgriAI'), findsOneWidget);
      await tester.tap(find.byType(DropdownButtonFormField<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('ગુજરાતી (Gujarati)').last);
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

  test('offline demo session restores and logs out without backend', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.init();
    final provider = AppProvider(
      storageService: storage,
      authService: _UnexpectedNetworkAuthService(
        apiService: ApiService(baseUrl: storage.getBaseUrl()),
      ),
    );

    await provider.login(
      email: AuthService.offlineDemoEmail,
      password: AuthService.offlineDemoPassword,
      rememberMe: true,
    );
    expect(provider.isAuthenticated, isTrue);
    expect(provider.isOfflineDemoSession, isTrue);

    final restoredProvider = AppProvider(
      storageService: storage,
      authService: _UnexpectedNetworkAuthService(
        apiService: ApiService(baseUrl: storage.getBaseUrl()),
      ),
    );
    expect(await restoredProvider.restoreAuthSession(), isTrue);
    expect(
      restoredProvider.currentUser?['email'],
      AuthService.offlineDemoEmail,
    );

    await restoredProvider.logout();
    expect(restoredProvider.isAuthenticated, isFalse);
    expect(storage.getOfflineDemoUser(), isNull);
    provider.dispose();
    restoredProvider.dispose();
  });
}

class _UnexpectedNetworkAuthService extends AuthService {
  _UnexpectedNetworkAuthService({required super.apiService});

  @override
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) {
    throw StateError('Offline demo authentication must not call the backend.');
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
