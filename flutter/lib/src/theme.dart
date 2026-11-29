import 'package:flutter/material.dart';

import 'tokens.g.dart';

/// The shared flat Material 3 theme. An app can supply its interaction accent.
ThemeData buildHouseTheme({Color? accent}) {
  final primary = accent ?? HsColors.accent;
  final onPrimary =
      (primary.computeLuminance() + 0.05) /
              (HsColors.onAccent.computeLuminance() + 0.05) >=
          HsA11y.minTextContrast
      ? HsColors.onAccent
      : HsColors.textPrimary;
  const text = TextTheme(
    displayLarge: HsType.display,
    displayMedium: HsType.display,
    displaySmall: HsType.numeral,
    headlineLarge: HsType.pageTitle,
    headlineMedium: HsType.pushedTitle,
    headlineSmall: HsType.section,
    titleLarge: HsType.pushedTitle,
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
    borderRadius: BorderRadius.all(Radius.circular(HsRadius.control)),
  );
  const rule = BorderSide(color: HsColors.rule, width: HsStroke.rule);
  const surface = RoundedRectangleBorder(
    side: rule,
    borderRadius: BorderRadius.all(Radius.circular(HsRadius.panel)),
  );
  const disabled = HsColors.textDisabled;
  const noColor = Colors.transparent;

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
    scaffoldBackgroundColor: HsColors.canvas,
    canvasColor: HsColors.canvas,
    shadowColor: noColor,
    disabledColor: disabled,
    dividerColor: HsColors.rule,
    splashFactory: NoSplash.splashFactory,
    colorScheme: ColorScheme.dark(
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: HsColors.accentWash,
      onPrimaryContainer: HsColors.textPrimary,
      secondary: HsColors.textSecondary,
      onSecondary: HsColors.canvas,
      surface: HsColors.canvas,
      onSurface: HsColors.textPrimary,
      onSurfaceVariant: HsColors.textSecondary,
      surfaceContainerLowest: HsColors.canvas,
      surfaceContainerLow: HsColors.panel,
      surfaceContainer: HsColors.panel,
      surfaceContainerHigh: HsColors.raised,
      surfaceContainerHighest: HsColors.raised,
      surfaceTint: noColor,
      shadow: noColor,
      scrim: HsColors.scrimBase,
      outline: HsColors.controlOutline,
      outlineVariant: HsColors.rule,
      error: HsStatus.danger,
      onError: HsColors.canvas,
    ),
    textTheme: text,
    iconTheme: const IconThemeData(
      color: HsHeader.iconColor,
      size: HsHeader.iconSize,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: HsColors.canvas,
      elevation: hsElevation,
      scrolledUnderElevation: hsElevation,
      surfaceTintColor: noColor,
      shadowColor: noColor,
      titleTextStyle: HsType.pushedTitle,
    ),
    cardTheme: const CardThemeData(
      color: HsColors.panel,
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
      fillColor: HsField.fill,
      border: fieldBorder(HsField.outline),
      enabledBorder: fieldBorder(HsField.outline),
      disabledBorder: fieldBorder(HsColors.rule),
      focusedBorder: fieldBorder(primary, HsField.focusOutlineWidth),
      errorBorder: fieldBorder(HsField.error),
      focusedErrorBorder: fieldBorder(HsField.error, HsField.focusOutlineWidth),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: HsSpace.titleToContent,
        vertical: HsSpace.panelPadding,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: HsUnselected.fill,
      selectedColor: HsSelected.fill,
      disabledColor: HsColors.raised,
      color: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return HsColors.raised;
        return states.contains(WidgetState.selected)
            ? HsSelected.fill
            : HsUnselected.fill;
      }),
      side: WidgetStateBorderSide.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? BorderSide(color: primary, width: HsSelected.outlineWidth)
            : const BorderSide(
                color: HsUnselected.outline,
                width: HsUnselected.outlineWidth,
              ),
      ),
      labelStyle: HsType.label.copyWith(
        color: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return disabled;
          return states.contains(WidgetState.selected)
              ? HsSelected.label
              : HsUnselected.label;
        }),
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(HsRadius.chip)),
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
        if (states.contains(WidgetState.disabled)) return HsColors.rule;
        return states.contains(WidgetState.selected)
            ? primary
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
        disabledBackgroundColor: HsColors.raised,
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
        backgroundColor: HsColors.raised,
        foregroundColor: HsColors.textPrimary,
        disabledForegroundColor: disabled,
        minimumSize: minimum,
        elevation: hsElevation,
        shadowColor: noColor,
        textStyle: HsType.label,
        shape: control,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: HsColors.textPrimary,
        disabledForegroundColor: disabled,
        minimumSize: minimum,
        textStyle: HsType.label,
        side: const BorderSide(
          color: HsColors.controlOutline,
          width: HsStroke.outline,
        ),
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
      backgroundColor: HsColors.panel,
      modalBarrierColor: HsColors.scrim,
      modalBackgroundColor: HsColors.panel,
      surfaceTintColor: noColor,
      elevation: hsElevation,
      modalElevation: hsElevation,
      shadowColor: noColor,
      shape: RoundedRectangleBorder(
        side: rule,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(HsRadius.sheet),
        ),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: HsColors.panel,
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
      backgroundColor: HsColors.raised,
      contentTextStyle: HsType.body,
      actionTextColor: primary,
      disabledActionTextColor: disabled,
      elevation: hsElevation,
      shape: control.copyWith(side: rule),
    ),
    dividerTheme: const DividerThemeData(
      color: HsColors.rule,
      thickness: HsStroke.rule,
      space: HsStroke.rule,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: HsProgress.fill,
      linearMinHeight: HsProgress.height,
      linearTrackColor: HsProgress.track,
      borderRadius: BorderRadius.zero,
    ),
    tooltipTheme: const TooltipThemeData(
      textStyle: HsType.caption,
      decoration: BoxDecoration(
        color: HsColors.raised,
        borderRadius: BorderRadius.all(Radius.circular(HsRadius.chip)),
      ),
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: HsColors.panel,
      elevation: hsElevation,
      shadowColor: noColor,
      surfaceTintColor: noColor,
      shape: surface,
    ),
  );
}
