import 'package:flutter/material.dart';

import 'keyboard_focus_outline.dart';
import 'tokens.g.dart';

/// Supply an outlined icon and its filled selected counterpart.
class HouseDestination {
  const HouseDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Adapts navigation and page margins to the available window width.
///
/// [settings] appears at the foot of the rail. On smaller windows callers can
/// expose the same action through their first page's header.
class HouseScaffold extends StatelessWidget {
  const HouseScaffold({
    super.key,
    required this.title,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.settings,
    this.onSettings,
  });

  final String title;
  final List<HouseDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;
  final HouseDestination? settings;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= HsLayout.railFrom;
        final margin = constraints.maxWidth >= HsLayout.wideFrom
            ? HsLayout.pageMarginWide
            : HsLayout.pageMargin;

        return KeyboardFocusOutline(
          child: Scaffold(
            body: SafeArea(
              bottom: useRail,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (useRail)
                    HouseRail(
                      title: title,
                      destinations: destinations,
                      selectedIndex: selectedIndex,
                      onDestinationSelected: onDestinationSelected,
                      settings: settings,
                      onSettings: onSettings,
                    ),
                  Expanded(
                    key: const ValueKey('page'),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: margin),
                      child: body,
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: useRail
                ? null
                : HouseBottomBar(
                    destinations: destinations,
                    selectedIndex: selectedIndex,
                    onDestinationSelected: onDestinationSelected,
                  ),
          ),
        );
      },
    );
  }
}

class HouseBottomBar extends StatelessWidget {
  const HouseBottomBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final List<HouseDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: HsBar.background,
        border: Border(
          top: BorderSide(color: HsBar.topRule, width: HsStroke.rule),
        ),
      ),
      child: SafeArea(
        top: false,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, destination) in destinations.indexed)
                Expanded(
                  child: _DestinationButton(
                    destination: destination,
                    selected: index == selectedIndex,
                    onTap: () => onDestinationSelected(index),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class HouseRail extends StatelessWidget {
  const HouseRail({
    super.key,
    required this.title,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.settings,
    this.onSettings,
  });

  final String title;
  final List<HouseDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final HouseDestination? settings;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    final scale =
        MediaQuery.textScalerOf(context).scale(HsBar.labelStyle.fontSize!) /
        HsBar.labelStyle.fontSize!;

    return SizedBox(
      width: HsRail.width * scale.clamp(1.0, 2.0),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: HsRail.background,
          border: BorderDirectional(
            end: BorderSide(color: HsRail.sideRule, width: HsStroke.rule),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: HsSpace.titleToContent,
                horizontal: HsSpace.grid,
              ),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: HsRail.titleStyle,
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  for (final (index, destination) in destinations.indexed)
                    _DestinationButton(
                      destination: destination,
                      selected: index == selectedIndex,
                      onTap: () => onDestinationSelected(index),
                    ),
                ],
              ),
            ),
            if (settings != null)
              _DestinationButton(destination: settings!, onTap: onSettings),
          ],
        ),
      ),
    );
  }
}

class _DestinationButton extends StatelessWidget {
  const _DestinationButton({
    required this.destination,
    this.selected = false,
    required this.onTap,
  });

  final HouseDestination destination;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: destination.label,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: HsBar.height),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: HsSpace.grid),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: HsBar.pillWidth,
                    height: HsBar.pillHeight,
                    decoration: BoxDecoration(
                      color: selected ? HsBar.pillColor : Colors.transparent,
                      borderRadius: const BorderRadius.all(
                        Radius.circular(HsRadius.full),
                      ),
                    ),
                    child: Icon(
                      selected ? destination.selectedIcon : destination.icon,
                      size: HsHeader.iconSize,
                      color: selected ? accent : HsBar.unselectedIcon,
                    ),
                  ),
                  const SizedBox(height: HsSpace.grid),
                  Text(
                    destination.label,
                    textAlign: TextAlign.center,
                    style: HsBar.labelStyle.copyWith(
                      color: selected ? accent : HsBar.unselectedLabel,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
