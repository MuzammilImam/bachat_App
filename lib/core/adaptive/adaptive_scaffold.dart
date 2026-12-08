import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'adaptive_platform.dart';

class AdaptiveNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const AdaptiveNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

/// Platform & Breakpoint Adaptive Root Scaffold:
/// - Tablet (>=600dp): NavigationRail + Content
/// - iOS Phone: Native CupertinoTabBar (Apple HIG translucent bar)
/// - Android Phone: Native Material Design 3 NavigationBar
class AdaptiveNavigationScaffold extends StatelessWidget {
  final PreferredSizeWidget appBar;
  final Widget? drawer;
  final int currentIndex;
  final ValueChanged<int> onIndexChanged;
  final List<AdaptiveNavItem> destinations;
  final List<Widget> pages;

  const AdaptiveNavigationScaffold({
    super.key,
    required this.appBar,
    this.drawer,
    required this.currentIndex,
    required this.onIndexChanged,
    required this.destinations,
    required this.pages,
  });

  @override
  Widget build(BuildContext context) {
    final isApple = AdaptivePlatform.isApple(context);
    final isTablet = AdaptivePlatform.isTablet(context);
    final themePrimary = Theme.of(context).colorScheme.primary;

    if (isTablet) {
      return Scaffold(
        backgroundColor: AppColors.surfaceBackground,
        appBar: appBar,
        drawer: drawer,
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: currentIndex,
              onDestinationSelected: (idx) {
                AdaptivePlatform.tapFeedback(context);
                onIndexChanged(idx);
              },
              backgroundColor: AppColors.surfaceCard,
              indicatorColor: AppColors.primaryLight,
              labelType: NavigationRailLabelType.all,
              destinations: destinations
                  .map(
                    (d) => NavigationRailDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.activeIcon, color: themePrimary),
                      label: Text(d.label),
                    ),
                  )
                  .toList(),
            ),
            const VerticalDivider(width: 1, color: AppColors.surfaceBorder),
            Expanded(
              child: IndexedStack(index: currentIndex, children: pages),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surfaceBackground,
      appBar: appBar,
      drawer: drawer,
      body: IndexedStack(index: currentIndex, children: pages),
      bottomNavigationBar: isApple
          ? CupertinoTabBar(
              currentIndex: currentIndex,
              onTap: (idx) {
                AdaptivePlatform.tapFeedback(context);
                onIndexChanged(idx);
              },
              activeColor: themePrimary,
              inactiveColor: AppColors.textSecondary,
              backgroundColor: AppColors.surfaceCard.withAlpha(240),
              items: destinations
                  .map(
                    (d) => BottomNavigationBarItem(
                      icon: Icon(d.icon),
                      activeIcon: Icon(d.activeIcon),
                      label: d.label,
                    ),
                  )
                  .toList(),
            )
          : Container(
              decoration: const BoxDecoration(
                color: AppColors.surfaceCard,
                border: Border(top: BorderSide(color: AppColors.surfaceBorder)),
              ),
              child: SafeArea(
                child: NavigationBar(
                  selectedIndex: currentIndex,
                  onDestinationSelected: (idx) {
                    AdaptivePlatform.tapFeedback(context);
                    onIndexChanged(idx);
                  },
                  backgroundColor: AppColors.surfaceCard,
                  indicatorColor: AppColors.primaryLight,
                  elevation: 0,
                  destinations: destinations
                      .map(
                        (d) => NavigationDestination(
                          icon: Icon(d.icon),
                          selectedIcon: Icon(d.activeIcon, color: themePrimary),
                          label: d.label,
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
    );
  }
}

/// Platform-Adaptive Confirm Dialog (CupertinoAlertDialog on iOS, AlertDialog on Android)
Future<bool> showAdaptiveConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String cancelLabel,
  required String confirmLabel,
  bool destructive = false,
}) async {
  if (AdaptivePlatform.isApple(context)) {
    final result = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(cancelLabel),
          ),
          CupertinoDialogAction(
            isDestructiveAction: destructive,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(cancelLabel),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: destructive ? AppColors.negative : AppColors.primary,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
