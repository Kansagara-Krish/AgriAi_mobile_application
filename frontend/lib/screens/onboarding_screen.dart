import 'package:flutter/material.dart';

import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import 'main_navigation_shell.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  void _finishOnboarding() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainNavigationShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pages = [
      (
        title: l10n.onboardingTitle1,
        description: l10n.onboardingDesc1,
        icon: Icons.center_focus_strong_rounded,
        color: AppTheme.primaryGreen,
      ),
      (
        title: l10n.onboardingTitle2,
        description: l10n.onboardingDesc2,
        icon: Icons.terrain_rounded,
        color: AppTheme.secondaryGreen,
      ),
      (
        title: l10n.onboardingTitle3,
        description: l10n.onboardingDesc3,
        icon: Icons.hub_rounded,
        color: AppTheme.primaryDarkGreen,
      ),
    ];
    return Scaffold(
      body: Column(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: TextButton(
              onPressed: _finishOnboarding,
              child: Text(
                l10n.onboardingSkip,
                style: const TextStyle(
                  color: AppTheme.secondaryGreen,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: pages.length,
              onPageChanged: (idx) => setState(() => _currentIndex = idx),
              itemBuilder: (context, idx) {
                final page = pages[idx];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 70,
                        backgroundColor: page.color.withValues(alpha: 0.12),
                        child: Icon(page.icon, size: 70, color: page.color),
                      ),
                      const SizedBox(height: 36),
                      Text(
                        page.title,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary(context),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        page.description,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          color: AppTheme.textSecondary(context),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              pages.length,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _currentIndex == i ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _currentIndex == i
                      ? AppTheme.primaryGreen
                      : Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 16.0,
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (_currentIndex < pages.length - 1) {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  } else {
                    _finishOnboarding();
                  }
                },
                child: Text(
                  _currentIndex == pages.length - 1
                      ? l10n.onboardingGetStarted
                      : l10n.commonNext,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
