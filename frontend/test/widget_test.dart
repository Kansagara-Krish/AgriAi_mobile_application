import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:frontend/main.dart';
import 'package:frontend/components/agri_bottom_nav_dock.dart';
import 'package:frontend/providers/app_provider.dart';
import 'package:frontend/screens/dashboard_screen.dart';
import 'package:frontend/screens/login_screen.dart';
import 'package:frontend/screens/registration_screen.dart';
import 'package:frontend/screens/splash_screen.dart';
import 'package:frontend/services/storage_service.dart';
import 'package:frontend/services/api_service.dart';
import 'package:frontend/services/auth_service.dart';

class _UnauthenticatedAuthService extends AuthService {
  _UnauthenticatedAuthService({required super.apiService});

  @override
  Future<Map<String, dynamic>?> restoreSession() async => null;
}

void main() {
  testWidgets('AgriAI app initialization smoke test', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 28, bottom: 24);
    tester.view.viewPadding = const FakeViewPadding(top: 28, bottom: 24);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);
    addTearDown(tester.view.resetViewInsets);

    SharedPreferences.setMockInitialValues({});
    final storageService = StorageService();
    await storageService.init();

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppProvider(
          storageService: storageService,
          authService: _UnauthenticatedAuthService(
            apiService: ApiService(baseUrl: storageService.getBaseUrl()),
          ),
        ),
        child: const AgriAiApp(),
      ),
    );

    await tester.pump();
    expect(find.byType(SafeArea), findsOneWidget);
    expect(
      MediaQuery.paddingOf(tester.element(find.byType(SplashScreen))),
      EdgeInsets.zero,
    );
    expect(tester.getTopLeft(find.byType(Scaffold)).dy, 28);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.byType(AgriAiApp), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);

    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pumpAndSettle();
    expect(
      MediaQuery.viewInsetsOf(tester.element(find.byType(LoginScreen))).bottom,
      280,
    );
    await tester.ensureVisible(find.text('Login'));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text('Login')).bottom,
      lessThanOrEqualTo(800 - 280),
    );

    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.byType(RegistrationScreen), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(find.text('Create account'), findsOneWidget);
    tester.view.viewInsets = const FakeViewPadding(bottom: 280);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Create account'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text('Create account')).bottom,
      lessThanOrEqualTo(800 - 280),
    );

    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(RegistrationScreen)))
        .push(MaterialPageRoute<void>(builder: (_) => const DashboardScreen()));
    await tester.pumpAndSettle();
    expect(find.byType(AgriBottomNavDock), findsOneWidget);
    expect(
      tester.getRect(find.byType(AgriBottomNavDock)).bottom,
      lessThanOrEqualTo(800 - 24),
    );
  });
}
