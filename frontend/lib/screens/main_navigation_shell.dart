import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../components/agri_app_drawer.dart';
import '../components/agri_floating_bottom_bar.dart';
import '../components/connection_status_badge.dart';
import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import 'dashboard_screen.dart';
import 'history_screen.dart';
import 'integrated_advisory_screen.dart';
import 'leaf_disease_screen.dart';

class MainNavigationShell extends StatefulWidget {
  final int initialIndex;

  const MainNavigationShell({super.key, this.initialIndex = 0});

  static MainNavigationShellState? maybeOf(BuildContext context) {
    return context.findAncestorStateOfType<MainNavigationShellState>();
  }

  static MainNavigationShellState of(BuildContext context) {
    final state = maybeOf(context);
    assert(state != null, 'No MainNavigationShell found in context');
    return state!;
  }

  static MainNavigationShellState? _activeInstance;

  static bool switchGlobalTab(int index) {
    final instance = _activeInstance;
    if (instance != null && instance.mounted) {
      instance.switchTab(index);
      return true;
    }
    return false;
  }

  @override
  State<MainNavigationShell> createState() => MainNavigationShellState();
}

class MainNavigationShellState extends State<MainNavigationShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late int _currentIndex;
  late final PageController _pageController;

  int get currentIndex => _currentIndex;

  void openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
    MainNavigationShell._activeInstance = this;
  }

  @override
  void dispose() {
    if (identical(MainNavigationShell._activeInstance, this)) {
      MainNavigationShell._activeInstance = null;
    }
    _pageController.dispose();
    super.dispose();
  }

  void switchTab(int index) {
    if (index == _currentIndex) return;

    setState(() {
      _currentIndex = index;
    });

    final provider = Provider.of<AppProvider>(context, listen: false);
    if (index == 3) {
      provider.markHistoryAsViewed();
    }
    provider.setNavIndex(index);

    if (_pageController.hasClients) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final appBarColor = AppTheme.isDark(context)
        ? AppTheme.darkSurface
        : const Color(0xFF145B44);
    final pageTitle = switch (_currentIndex) {
      1 => l10n.diseaseVisionTitle,
      2 => l10n.integratedScreenTitle,
      3 => l10n.historyScreenTitle,
      _ => l10n.dashboardTitle,
    };
    return Scaffold(
      key: _scaffoldKey,
      drawerScrimColor: Colors.black.withValues(alpha: 0.34),
      appBar: AppBar(
        toolbarHeight: 56,
        leadingWidth: 64,
        automaticallyImplyLeading: false,
        backgroundColor: appBarColor,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        scrolledUnderElevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.16),
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          reverseDuration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          layoutBuilder: (currentChild, previousChildren) => Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [...previousChildren, ?currentChild],
          ),
          transitionBuilder: (child, animation) {
            final eased = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            return FadeTransition(
              opacity: eased,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.16),
                  end: Offset.zero,
                ).animate(eased),
                child: child,
              ),
            );
          },
          child: Text(
            pageTitle,
            key: ValueKey(_currentIndex),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        leading: Center(
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
            ),
            child: IconButton(
              tooltip: l10n.commonMenu,
              onPressed: openDrawer,
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.menu_rounded, color: Colors.white),
            ),
          ),
        ),
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 14),
            child: Center(child: ConnectionStatusBadge(showLabel: false)),
          ),
        ],
      ),
      drawer: const AgriAppDrawer(),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (idx) {
          if (_currentIndex != idx) {
            setState(() => _currentIndex = idx);
            context.read<AppProvider>().setNavIndex(idx);
          }
        },
        children: const [
          DashboardScreen(),
          LeafDiseaseScreen(),
          IntegratedAdvisoryScreen(),
          HistoryScreen(),
        ],
      ),
      bottomNavigationBar: AgriFloatingBottomBar(
        currentIndex: _currentIndex,
        onTabSelected: switchTab,
      ),
    );
  }
}
