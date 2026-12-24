import 'package:flutter/material.dart';

import 'keyboard_focus_outline.dart';
import 'room.dart';
import 'tokens.g.dart';
import 'words.dart';

/// A place in the app. The icons are from version 1 and are no longer drawn.
class HouseDestination {
  const HouseDestination({this.icon, this.selectedIcon, required this.label});

  final IconData? icon;
  final IconData? selectedIcon;
  final String label;
}

List<String> _places(List<HouseDestination> destinations) => [
  for (final destination in destinations) destination.label,
];

/// The version 1 frame, now with the words bar. New pages use `HouseFrame`,
/// which also places the name and the main action.
class HouseScaffold extends StatelessWidget {
  const HouseScaffold({
    super.key,
    this.railLeading,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.settings,
    this.onSettings,
  });

  final Widget? railLeading;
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
        final useRail = HouseRoom.wordsBeside(constraints.biggest);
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
                      leading: railLeading,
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

/// [HouseWordsBar] under its version 1 name.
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
  Widget build(BuildContext context) => HouseWordsBar(
    places: _places(destinations),
    current: selectedIndex,
    onPlace: onDestinationSelected,
  );
}

/// [HouseWordsSide] under its version 1 name.
class HouseRail extends StatelessWidget {
  const HouseRail({
    super.key,
    this.leading,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.settings,
    this.onSettings,
  });

  final Widget? leading;
  final List<HouseDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final HouseDestination? settings;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) => HouseWordsSide(
    leading: leading,
    places: _places(destinations),
    current: selectedIndex,
    onPlace: onDestinationSelected,
    last: settings?.label,
    onLast: onSettings,
  );
}
