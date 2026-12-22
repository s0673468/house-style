import 'package:flutter/material.dart';

import 'tokens.g.dart';

/// The fine line around something chosen: the app's sand, laid thinly over the
/// sand wash.
Color houseChosenLine(Color accent) => accent == HsColors.sand
    ? HsSelected.outline
    : Color.lerp(HsColors.sandWash, accent, .56)!;

/// The shared flat Material 3 theme. An app can supply its interaction accent.
ThemeData buildHouseTheme({Color? accent}) {
  final primary = accent ?? HsColors.sand;
  final onPrimary =
      (primary.computeLuminance() + 0.05) /
              (HsColors.onSand.computeLuminance() + 0.05) >=
          HsA11y.minTextContrast
      ? HsColors.onSand
      : HsColors.text;
  const text = TextTheme(
    displayLarge: HsType.displayLarge,
    displayMedium: HsType.display,
    displaySmall: HsType.display,
    headlineLarge: HsType.name,
    headlineMedium: HsType.name,
    headlineSmall: HsType.section,
    titleLarge: HsType.name,
    titleMedium: HsType.section,
    titleSmall: HsType.label,
    bodyLarge: HsType.body,
    bodyMedium: HsType.body,
    bodySmall: HsType.supporting,
    labelLarge: HsType.label,
    labelMedium: HsType.supporting,
    labelSmall: HsType.caption,
  );
  const minimum = Size.square(HsLayout.touchTarget);
  const control = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(HsRadius.word)),
  );
  const surface = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(HsRadius.object)),
  );
  const disabled = HsColors.quiet;
  const noColor = Colors.transparent;
  final chosen = houseChosenLine(primary);

  OutlineInputBorder fieldBorder(
    Color color, [
    double width = HsStroke.outline,
  ]) => OutlineInputBorder(
    borderRadius: const BorderRadius.all(Radius.circular(HsField.radius)),
    borderSide: BorderSide(color: color, width: width),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    scaffoldBackgroundColor: HsColors.ground,
    canvasColor: HsColors.ground,
    shadowColor: noColor,
    disabledColor: disabled,
    dividerColor: HsColors.line,
    splashFactory: NoSplash.splashFactory,
    colorScheme: ColorScheme.dark(
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: HsColors.sandWash,
      onPrimaryContainer: HsColors.text,
      secondary: HsColors.soft,
      onSecondary: HsColors.ground,
      surface: HsColors.ground,
      onSurface: HsColors.text,
      onSurfaceVariant: HsColors.soft,
      surfaceContainerLowest: HsColors.ground,
      surfaceContainerLow: HsColors.lift,
      surfaceContainer: HsColors.lift,
      surfaceContainerHigh: HsColors.lift2,
      surfaceContainerHighest: HsColors.lift2,
      surfaceTint: noColor,
      shadow: noColor,
      scrim: HsColors.scrimBase,
      outline: HsColors.controlOutline,
      outlineVariant: HsColors.line,
      error: HsStatus.danger,
      onError: HsColors.ground,
    ),
    textTheme: text,
    iconTheme: const IconThemeData(
      color: HsHeader.iconColor,
      size: HsHeader.iconSize,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: HsColors.ground,
      elevation: hsElevation,
      scrolledUnderElevation: hsElevation,
      surfaceTintColor: noColor,
      shadowColor: noColor,
      titleTextStyle: HsType.name,
    ),
    cardTheme: const CardThemeData(
      color: HsColors.lift,
      elevation: hsElevation,
      shadowColor: noColor,
      surfaceTintColor: noColor,
      shape: surface,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      constraints: const BoxConstraints(minHeight: HsField.height),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      labelStyle: HsField.labelStyle,
      floatingLabelStyle: HsField.labelStyle,
      hintStyle: HsType.supporting,
      errorStyle: HsType.supporting.copyWith(color: HsField.error),
      filled: true,
      fillColor: HsField.fill,
      border: fieldBorder(HsField.outline),
      enabledBorder: fieldBorder(HsField.outline),
      disabledBorder: fieldBorder(HsField.outline),
      focusedBorder: fieldBorder(primary, HsField.focusOutlineWidth),
      errorBorder: fieldBorder(HsField.error),
      focusedErrorBorder: fieldBorder(HsField.error, HsField.focusOutlineWidth),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: HsSpace.titleToContent,
        vertical: HsSpace.titleToContent,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: HsUnselected.fill,
      selectedColor: HsSelected.fill,
      disabledColor: HsColors.lift2,
      color: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return HsColors.lift2;
        return states.contains(WidgetState.selected)
            ? HsSelected.fill
            : HsUnselected.fill;
      }),
      side: WidgetStateBorderSide.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? BorderSide(color: chosen, width: HsSelected.outlineWidth)
            : const BorderSide(
                color: HsUnselected.outline,
                width: HsUnselected.outlineWidth,
              ),
      ),
      labelStyle: HsType.body.copyWith(
        color: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return disabled;
          return states.contains(WidgetState.selected)
              ? HsSelected.label
              : HsUnselected.label;
        }),
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(HsRadius.word)),
      ),
      showCheckmark: false,
      elevation: hsElevation,
      pressElevation: hsElevation,
      shadowColor: noColor,
      surfaceTintColor: noColor,
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? HsSwitch.onTrack
            : HsSwitch.offTrack,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return HsColors.line;
        return states.contains(WidgetState.selected)
            ? chosen
            : HsSwitch.offOutline;
      }),
      trackOutlineWidth: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? HsSwitch.onOutlineWidth
            : HsStroke.outline,
      ),
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return disabled;
        return states.contains(WidgetState.selected)
            ? primary
            : HsSwitch.offThumb;
      }),
    ),
    sliderTheme: SliderThemeData(
      trackHeight: HsSlider.activeWidth,
      trackShape: const RectangularSliderTrackShape(),
      activeTrackColor: primary,
      inactiveTrackColor: HsSlider.inactive,
      thumbColor: primary,
      thumbShape: const RoundSliderThumbShape(
        elevation: hsElevation,
        pressedElevation: hsElevation,
      ),
      valueIndicatorTextStyle: HsType.caption.copyWith(color: onPrimary),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        disabledBackgroundColor: HsColors.lift2,
        disabledForegroundColor: disabled,
        minimumSize: minimum,
        elevation: hsElevation,
        shadowColor: noColor,
        textStyle: HsType.label,
        shape: control,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: HsColors.lift2,
        foregroundColor: HsColors.text,
        disabledForegroundColor: disabled,
        minimumSize: minimum,
        elevation: hsElevation,
        shadowColor: noColor,
        textStyle: HsType.label,
        shape: control,
      ),
    ),
    // A quiet button is a lifted shape. No line, despite Material's name.
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: HsColors.lift,
        foregroundColor: HsColors.text,
        disabledForegroundColor: disabled,
        minimumSize: minimum,
        textStyle: HsType.label,
        side: BorderSide.none,
        shape: control,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primary,
        disabledForegroundColor: disabled,
        minimumSize: minimum,
        textStyle: HsType.label,
        shape: control,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: minimum),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: HsColors.lift,
      modalBarrierColor: HsColors.scrim,
      modalBackgroundColor: HsColors.lift,
      surfaceTintColor: noColor,
      elevation: hsElevation,
      modalElevation: hsElevation,
      shadowColor: noColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(HsRadius.sheet),
        ),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: HsColors.lift,
      surfaceTintColor: noColor,
      shadowColor: noColor,
      barrierColor: HsColors.scrim,
      elevation: hsElevation,
      titleTextStyle: HsType.section,
      contentTextStyle: HsType.body,
      shape: surface,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      insetPadding: const EdgeInsets.fromLTRB(
        HsLayout.pageMargin,
        0,
        HsLayout.pageMargin,
        HsSpace.relatedLines,
      ),
      backgroundColor: HsColors.lift2,
      contentTextStyle: HsType.body,
      actionTextColor: primary,
      disabledActionTextColor: disabled,
      elevation: hsElevation,
      shape: control,
    ),
    dividerTheme: const DividerThemeData(
      color: HsColors.line,
      thickness: HsStroke.rule,
      space: HsStroke.rule,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: HsProgress.fill,
      linearMinHeight: HsProgress.height,
      linearTrackColor: HsProgress.track,
      borderRadius: const BorderRadius.all(Radius.circular(HsProgress.radius)),
    ),
    tooltipTheme: const TooltipThemeData(
      textStyle: HsType.caption,
      decoration: BoxDecoration(
        color: HsColors.lift2,
        borderRadius: BorderRadius.all(Radius.circular(HsRadius.word)),
      ),
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: HsColors.lift,
      elevation: hsElevation,
      shadowColor: noColor,
      surfaceTintColor: noColor,
      shape: surface,
    ),
  );
}
