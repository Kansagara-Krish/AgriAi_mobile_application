import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../services/auth_service.dart';
import 'main_navigation_shell.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _revealController;
  late final AnimationController _dotsController;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 760),
    );
    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1050),
    );
    _scaleAnimation = Tween<double>(begin: 0.96, end: 1).animate(
      CurvedAnimation(parent: _revealController, curve: Curves.easeOutCubic),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _revealController,
      curve: Curves.easeOut,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openApp();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (_reduceMotion) {
      _revealController.value = 1;
      _dotsController.stop();
    } else {
      if (!_revealController.isAnimating && _revealController.value == 0) {
        _revealController.forward();
      }
      if (!_dotsController.isAnimating) _dotsController.repeat();
    }
  }

  String _loadingMessage(String languageCode) => switch (languageCode) {
    'hi' => 'आपका किसान डैशबोर्ड तैयार हो रहा है…',
    'gu' => 'તમારું ખેડૂત ડેશબોર્ડ તૈયાર થઈ રહ્યું છે…',
    _ => 'Preparing your farm dashboard…',
  };

  Future<void> _openApp() async {
    var isAuthenticated = false;
    String? startupError;
    try {
      isAuthenticated = await context.read<AppProvider>().restoreAuthSession();
    } on AuthException catch (error) {
      startupError = error.code;
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => isAuthenticated
            ? const MainNavigationShell()
            : LoginScreen(initialError: startupError),
      ),
    );
  }

  @override
  void dispose() {
    _revealController.dispose();
    _dotsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = AppLocalizations.of(context)?.localeName ?? 'en';
    return Scaffold(
      backgroundColor: AppTheme.primaryDarkGreen,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _scaleAnimation,
                child: Container(
                  width: 164,
                  height: 164,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.22),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Image.asset(
                      'assets/images/agriai_logo.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                AppLocalizations.of(context)!.appTitle,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _loadingMessage(languageCode),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: 190,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: _reduceMotion
                      ? Container(
                          height: 4,
                          color: Colors.white.withValues(alpha: 0.20),
                        )
                      : const LinearProgressIndicator(
                          minHeight: 4,
                          backgroundColor: Color(0x33FFFFFF),
                          color: AppTheme.freshLeafGreen,
                        ),
                ),
              ),
              const SizedBox(height: 12),
              AnimatedBuilder(
                animation: _dotsController,
                builder: (context, _) {
                  final active = (_dotsController.value * 3).floor() % 3;
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(3, (index) {
                      final isActive = !_reduceMotion && active == index;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: isActive ? 14 : 6,
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(
                            alpha: isActive ? 0.9 : 0.38,
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
