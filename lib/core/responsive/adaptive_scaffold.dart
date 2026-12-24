import 'package:flutter/material.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/routes.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/theme/app_layout.dart';

/// Tablet-aware scaffold wrapper that preserves the mobile layout on compact
/// screens (< 600px) and renders an RTL-safe [NavigationRail] on medium and
/// expanded widths.
class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    super.key,
    required this.currentRoute,
    required this.body,
    this.appBar,
    this.floatingActionButton,
  });

  final String currentRoute;
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final l10n = context.l10n;
    final destinations = <_NavDestination>[
      _NavDestination(
        route: ScreensName.home,
        icon: Icons.groups_outlined,
        selectedIcon: Icons.groups_rounded,
        label: l10n.allMembers,
      ),
      _NavDestination(
        route: ScreensName.finance,
        icon: Icons.account_balance_wallet_outlined,
        selectedIcon: Icons.account_balance_wallet_rounded,
        label: l10n.finance,
      ),
      _NavDestination(
        route: ScreensName.notifications,
        icon: Icons.notifications_outlined,
        selectedIcon: Icons.notifications_rounded,
        label: l10n.notifications,
      ),
      _NavDestination(
        route: ScreensName.sync,
        icon: Icons.sync_outlined,
        selectedIcon: Icons.sync_rounded,
        label: l10n.nearbySync,
      ),
      _NavDestination(
        route: ScreensName.meInfo,
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings_rounded,
        label: l10n.aboutApp,
      ),
    ];

    final rawIndex = destinations.indexWhere((d) => d.route == currentRoute);
    final selectedIndex = rawIndex >= 0 ? rawIndex : null;

    if (width < AppLayout.mediumBreakpoint) {
      return Scaffold(
        appBar: appBar,
        body: body,
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: selectedIndex != null
            ? NavigationBarTheme(
                data: NavigationBarThemeData(
                  backgroundColor: AppColors.surfaceLow,
                  indicatorColor: AppColors.primaryOpacity20,
                  iconTheme: WidgetStateProperty.resolveWith((states) {
                    final selected = states.contains(WidgetState.selected);
                    return IconThemeData(
                      color: selected
                          ? AppColors.primary
                          : AppColors.primaryLighter,
                    );
                  }),
                  labelTextStyle: WidgetStateProperty.resolveWith((states) {
                    final selected = states.contains(WidgetState.selected);
                    return TextStyle(
                      color: selected
                          ? AppColors.primary
                          : AppColors.primaryLighter,
                      fontSize: 12,
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.normal,
                    );
                  }),
                ),
                child: NavigationBar(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: (index) => _onDestinationSelected(
                    context,
                    destinations[index].route,
                  ),
                  destinations: [
                    for (final destination in destinations)
                      NavigationDestination(
                        icon: Icon(destination.icon),
                        selectedIcon: Icon(destination.selectedIcon),
                        label: destination.label,
                      ),
                  ],
                ),
              )
            : null,
      );
    }

    final isExpanded = AppLayout.isExpandedWidth(width);

    return Scaffold(
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      body: Row(
        children: [
          NavigationRail(
            extended: isExpanded,
            minExtendedWidth: 200,
            backgroundColor: AppColors.surfaceLow,
            indicatorColor: AppColors.primaryOpacity20,
            selectedIconTheme: const IconThemeData(color: AppColors.primary),
            unselectedIconTheme: const IconThemeData(
              color: AppColors.primaryLighter,
            ),
            selectedLabelTextStyle: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelTextStyle: const TextStyle(
              color: AppColors.primaryLighter,
            ),
            labelType: NavigationRailLabelType.none,
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) =>
                _onDestinationSelected(context, destinations[index].route),
            destinations: [
              for (final destination in destinations)
                NavigationRailDestination(
                  icon: Icon(destination.icon),
                  selectedIcon: Icon(destination.selectedIcon),
                  label: Text(
                    destination.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
          const VerticalDivider(
            width: 1,
            thickness: 1,
            color: AppColors.neutralBorder,
          ),
          Expanded(child: body),
        ],
      ),
    );
  }

  void _onDestinationSelected(BuildContext context, String targetRoute) {
    if (targetRoute == currentRoute) return;
    final navigator = Navigator.of(context);
    final route = buildTabRoute(targetRoute);
    if (targetRoute == ScreensName.home) {
      navigator.pushAndRemoveUntil(route, (r) => false);
      return;
    }
    navigator.pushAndRemoveUntil(
      route,
      (r) => r.settings.name == ScreensName.home,
    );
  }
}

class _NavDestination {
  const _NavDestination({
    required this.route,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final String route;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}
