import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'constants/theme.dart';
import 'services/storage_service.dart';
import 'providers/app_provider.dart';
import 'screens/splash_screen.dart';
import 'l10n/app_localizations.dart';
import 'services/farm_reminder_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storageService = StorageService();
  await storageService.init();
  await FarmReminderService.instance.initialize();

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider(storageService: storageService),
      child: const AgriAiApp(),
    ),
  );
}

class AgriAiApp extends StatelessWidget {
  const AgriAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: provider.themeMode,
      locale: provider.currentLocale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        final backgroundColor = provider.isDarkMode
            ? AppTheme.darkTheme.scaffoldBackgroundColor
            : AppTheme.lightTheme.scaffoldBackgroundColor;
        final overlayStyle = SystemUiOverlayStyle(
          statusBarColor: backgroundColor,
          statusBarIconBrightness: provider.isDarkMode
              ? Brightness.light
              : Brightness.dark,
          systemNavigationBarColor: backgroundColor,
          systemNavigationBarIconBrightness: provider.isDarkMode
              ? Brightness.light
              : Brightness.dark,
          systemNavigationBarDividerColor: backgroundColor,
        );

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlayStyle,
          child: ColoredBox(
            color: backgroundColor,
            child: SafeArea(
              child: ScrollConfiguration(
                behavior: const AgriScrollBehavior(),
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          ),
        );
      },
      home: const SplashScreen(),
    );
  }
}

class AgriScrollBehavior extends MaterialScrollBehavior {
  const AgriScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
}
