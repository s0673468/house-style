import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'action.dart';
import 'keyboard_focus_outline.dart';
import 'name.dart';
import 'room.dart';
import 'tokens.g.dart';
import 'words.dart';

/// Light system icons over the dark ground, edge to edge.
const houseSystemBars = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarDividerColor: Colors.transparent,
  systemNavigationBarIconBrightness: Brightness.light,
  systemStatusBarContrastEnforced: false,
  systemNavigationBarContrastEnforced: false,
);

/// The shared frame around an app's first pages: the name, the words, and the
/// main action in their fixed places.
///
/// On a phone, folded or unfolded, the words run along the bottom and each page
/// starts with a [HouseTopRow], which shows the name. On a laptop window, from
/// 1000 dp, and on a phone lying down the words and the name stand at the left.
/// The page keeps its state when the window changes.
///
/// The [body] is edge to edge at the top, so leave out a top [SafeArea], and
/// gets no side margin: scrolling content brings its own, [HouseRoom.margin].
class HouseFrame extends StatelessWidget {
  const HouseFrame({
    super.key,
    required this.name,
    required this.places,
    required this.current,
    required this.onPlace,
    required this.body,
    this.action,
  });

  final HouseName name;
  final List<String> places;
  final int current;
  final ValueChanged<int> onPlace;
  final Widget body;

  /// A [HouseMainButton] or [HouseSplitStrip], on screens that have one.
  final Widget? action;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final beside = HouseRoom.wordsBeside(constraints.biggest);
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: houseSystemBars,
        child: KeyboardFocusOutline(
          child: Material(
            color: HsColors.ground,
            child: SafeArea(
              top: false,
              bottom: false,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (beside)
                    HouseWordsSide(
                      name: name,
                      places: places,
                      current: current,
                      onPlace: onPlace,
                    ),
                  Expanded(
                    key: const ValueKey('page'),
                    child: Scaffold(
                      body: HouseFrameName(
                        name: name,
                        beside: beside,
                        child: body,
                      ),
                      bottomNavigationBar: beside && action == null
                          ? null
                          : HouseFoot(
                              action: action,
                              bar: beside
                                  ? null
                                  : HouseWordsBar(
                                      places: places,
                                      current: current,
                                      onPlace: onPlace,
                                    ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
