import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../components/agri_app_drawer.dart';
import '../components/agri_floating_bottom_bar.dart';
import '../providers/app_provider.dart';
import 'dashboard_screen.dart';
import 'history_screen.dart';
import 'integrated_advisory_screen.dart';
import 'leaf_disease_screen.dart';

class MainNavigationShell extends StatefulWidget {
  final int initialIndex;

  const MainNavigationShell({
    super.key,
    this.initialIndex = 0,
  });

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
    return Scaffold(
      key: _scaffoldKey,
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
