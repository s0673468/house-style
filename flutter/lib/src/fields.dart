import 'package:flutter/material.dart';

import 'lifted.dart';
import 'tokens.g.dart';

/// A text field with its label above it, as the house style asks.
///
/// The field is a filled shape without a line: the lift colour on the ground,
/// the second lift inside an object or a sheet. The label never floats into it. Error text appears below in the danger colour
/// through the theme's [InputDecorationTheme].
class HouseTextField extends StatelessWidget {
  const HouseTextField({
    super.key,
    required this.label,
    this.controller,
    this.hintText,
    this.errorText,
    this.inPanel = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController? controller;
  final String? hintText;
  final String? errorText;

  /// Forces the fill for the inside of an object. One inside a `HouseObject` or a
  /// sheet finds that out by itself.
  final bool inPanel;
  final bool enabled;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Text(
              label,
              style: HsField.labelStyle.copyWith(color: HsColors.textSecondary),
            ),
          ),
          const SizedBox(height: HsSpace.relatedLines),
          Semantics(
            label: label,
            textField: true,
            child: TextField(
              controller: controller,
              enabled: enabled,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              maxLines: maxLines,
              decoration: InputDecoration(
                hintText: hintText,
                errorText: errorText,
                filled: true,
                fillColor: inPanel || HouseLifted.of(context)
                    ? HsField.fillInPanel
                    : HsField.fill,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
