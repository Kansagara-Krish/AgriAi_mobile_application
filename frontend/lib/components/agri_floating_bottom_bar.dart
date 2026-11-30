import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../screens/dashboard_screen.dart';
import '../screens/history_screen.dart';
import '../screens/integrated_advisory_screen.dart';
import '../screens/leaf_disease_screen.dart';
import '../screens/main_navigation_shell.dart';
import 'agri_bottom_nav_dock.dart';

class AgriNavDestinationHelper {
  static void navigateToTab(
    BuildContext context,
    int targetIndex,
    int currentIndex,
  ) {
    if (targetIndex == currentIndex) return;

    final shell = MainNavigationShell.maybeOf(context);
    if (shell != null) {
      shell.switchTab(targetIndex);
      return;
    }

    final provider = Provider.of<AppProvider>(context, listen: false);
    if (targetIndex == 3) {
      provider.markHistoryAsViewed();
    }

    if (targetIndex == 0) {
      // Pop back to Dashboard if it is in the navigator stack
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const DashboardScreen()),
        );
      }
      return;
    }

    Widget destination;
    switch (targetIndex) {
      case 1:
        destination = const LeafDiseaseScreen();
        break;
      case 2:
        destination = const IntegratedAdvisoryScreen();
        break;
      case 3:
        destination = const HistoryScreen();
        break;
      default:
        return;
    }

    if (currentIndex == 0) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => destination),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => destination),
      );
    }
  }
}

class AgriFloatingBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTabSelected;

  const AgriFloatingBottomBar({
    super.key,
    required this.currentIndex,
    this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return SafeArea(
      top: false,
      bottom: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
        child: AgriBottomNavDock(
          currentIndex: currentIndex,
          hasUnseenHistory: provider.hasUnseenHistory,
          onTabSelected: (idx) {
            if (onTabSelected != null) {
              onTabSelected!(idx);
              return;
            }
            final shell = MainNavigationShell.maybeOf(context);
            if (shell != null) {
              shell.switchTab(idx);
              return;
            }
            AgriNavDestinationHelper.navigateToTab(context, idx, currentIndex);
          },
        ),
      ),
    );
  }
}
