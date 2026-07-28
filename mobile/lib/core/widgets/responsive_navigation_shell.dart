import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vasool_os/core/constants/app_constants.dart';
import 'package:vasool_os/l10n/app_localizations.dart';
import 'package:vasool_os/shared/design_system/design_system.dart';

class ResponsiveNavigationShell extends StatelessWidget {
  const ResponsiveNavigationShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final List<NavigationDestination> destinations = <NavigationDestination>[
      NavigationDestination(
        icon: const Icon(Icons.dashboard_outlined),
        selectedIcon: const Icon(Icons.dashboard_rounded),
        label: localizations.dashboard,
      ),
      NavigationDestination(
        icon: const Icon(Icons.people_outline_rounded),
        selectedIcon: const Icon(Icons.people_rounded),
        label: localizations.customers,
      ),
      NavigationDestination(
        icon: const Icon(Icons.payments_outlined),
        selectedIcon: const Icon(Icons.payments_rounded),
        label: localizations.collections,
      ),
      NavigationDestination(
        icon: const Icon(Icons.analytics_outlined),
        selectedIcon: const Icon(Icons.analytics_rounded),
        label: localizations.reports,
      ),
      NavigationDestination(
        icon: const Icon(Icons.settings_outlined),
        selectedIcon: const Icon(Icons.settings_rounded),
        label: localizations.settings,
      ),
    ];
    // Collections is the app's primary daily task, so it gets the floating
    // center spot; the other four split evenly (2 and 2) around it.
    const int floatingIndex = 2;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool showRail =
            constraints.maxWidth >= AppConstants.expandedBreakpoint;
        if (showRail) {
          return Scaffold(
            body: Row(
              children: <Widget>[
                SafeArea(
                  child: NavigationRail(
                    selectedIndex: navigationShell.currentIndex,
                    onDestinationSelected: _goToBranch,
                    destinations: destinations
                        .map(
                          (NavigationDestination destination) =>
                              NavigationRailDestination(
                                icon: destination.icon,
                                selectedIcon: destination.selectedIcon,
                                label: Text(destination.label),
                              ),
                        )
                        .toList(growable: false),
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: navigationShell),
              ],
            ),
          );
        }

        return Scaffold(
          body: navigationShell,
          extendBody: true,
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: _WaveNavigationBar(
              destinations: destinations,
              selectedIndex: navigationShell.currentIndex,
              floatingIndex: floatingIndex,
              onDestinationSelected: _goToBranch,
            ),
          ),
        );
      },
    );
  }

  void _goToBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}

/// The app's signature floating nav bar: a theme-aware pill with a gently
/// undulating top edge, split evenly around one destination
/// ([floatingIndex]) rendered as a solid, elevated button that pops above
/// the bar itself.
class _WaveNavigationBar extends StatelessWidget {
  const _WaveNavigationBar({
    required this.destinations,
    required this.selectedIndex,
    required this.floatingIndex,
    required this.onDestinationSelected,
  });

  final List<NavigationDestination> destinations;
  final int floatingIndex;
  final ValueChanged<int> onDestinationSelected;
  final int selectedIndex;

  static const double _barHeight = 64;
  static const double _bumpDiameter = 58;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color barColor = isDark ? AppColors.cardDark : AppColors.cardLight;
    final Color iconColor = theme.colorScheme.onSurfaceVariant;
    // Both sides get equal Expanded width regardless of item count, so a
    // fixed-width gap between them — sized to match the floating button —
    // always lands at the bar's true horizontal center (50%), exactly
    // where the Stack's bottomCenter-aligned button renders below.
    final List<NavigationDestination> leftDestinations = <NavigationDestination>[
      for (int i = 0; i < floatingIndex; i++) destinations[i],
    ];
    final List<NavigationDestination> rightDestinations = <NavigationDestination>[
      for (int i = floatingIndex + 1; i < destinations.length; i++)
        destinations[i],
    ];

    Widget destinationRow(List<NavigationDestination> group, int offset) =>
        Row(
          children: <Widget>[
            for (int i = 0; i < group.length; i++)
              Expanded(
                child: _DestinationIcon(
                  destination: group[i],
                  selected: (offset + i) == selectedIndex,
                  iconColor: iconColor,
                  onTap: () => onDestinationSelected(offset + i),
                ),
              ),
          ],
        );

    return SizedBox(
      height: _barHeight + _bumpDiameter / 2,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: <Widget>[
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: _barHeight,
              decoration: BoxDecoration(
                borderRadius: AppRadii.pill,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: theme.colorScheme.shadow.withValues(alpha: isDark ? 0.4 : 0.12),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipPath(
                clipper: const _WaveBarClipper(),
                child: ColoredBox(
                  color: barColor,
                  child: Row(
                    children: <Widget>[
                      Expanded(child: destinationRow(leftDestinations, 0)),
                      const SizedBox(width: _bumpDiameter),
                      Expanded(
                        child: destinationRow(
                          rightDestinations,
                          floatingIndex + 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          _FloatingDestinationBump(
            destination: destinations[floatingIndex],
            selected: selectedIndex == floatingIndex,
            onTap: () => onDestinationSelected(floatingIndex),
          ),
        ],
      ),
    );
  }
}

class _DestinationIcon extends StatelessWidget {
  const _DestinationIcon({
    required this.destination,
    required this.selected,
    required this.iconColor,
    required this.onTap,
  });

  final NavigationDestination destination;
  final Color iconColor;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: InkWell(
        onTap: onTap,
        child: Center(
          child: AnimatedContainer(
            duration: AppDurations.standard,
            curve: AppCurves.emphasize,
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: selected
                  ? theme.colorScheme.primaryContainer
                  : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: IconTheme(
              data: IconThemeData(
                color: selected ? theme.colorScheme.primary : iconColor,
                size: 22,
              ),
              child: selected
                  ? (destination.selectedIcon ?? destination.icon)
                  : destination.icon,
            ),
          ),
        ),
      ),
    );
  }
}

/// The featured destination — always a solid accent circle, slightly
/// darker when it's the active tab.
class _FloatingDestinationBump extends StatelessWidget {
  const _FloatingDestinationBump({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final NavigationDestination destination;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppDurations.standard,
          curve: AppCurves.emphasize,
          width: _WaveNavigationBar._bumpDiameter,
          height: _WaveNavigationBar._bumpDiameter,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected ? AppColors.primaryDark : theme.colorScheme.primary,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: theme.colorScheme.primary.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: IconTheme(
            data: IconThemeData(color: theme.colorScheme.onPrimary, size: 26),
            child: destination.selectedIcon ?? destination.icon,
          ),
        ),
      ),
    );
  }
}

/// Clips a pill shape whose top edge undulates in gentle waves instead of
/// running flat, giving the bar its organic "floating" silhouette.
class _WaveBarClipper extends CustomClipper<Path> {
  const _WaveBarClipper();

  @override
  Path getClip(Size size) {
    final double w = size.width;
    final double h = size.height;
    final double cornerRadius = h / 2;
    final double waveHeight = h * 0.16;
    const int humps = 3;
    final double waveSpan = w - cornerRadius * 2;
    final double segment = waveSpan / humps;

    final Path path = Path()..moveTo(cornerRadius, 0);

    double x = cornerRadius;
    for (int i = 0; i < humps; i++) {
      final double midX = x + segment / 2;
      final double endX = x + segment;
      final double direction = i.isEven ? -1.0 : 1.0;
      path.quadraticBezierTo(midX, waveHeight * direction, endX, 0);
      x = endX;
    }

    path
      ..quadraticBezierTo(w, 0, w, cornerRadius)
      ..lineTo(w, h - cornerRadius)
      ..quadraticBezierTo(w, h, w - cornerRadius, h)
      ..lineTo(cornerRadius, h)
      ..quadraticBezierTo(0, h, 0, h - cornerRadius)
      ..lineTo(0, cornerRadius)
      ..quadraticBezierTo(0, 0, cornerRadius, 0)
      ..close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
