import 'package:flutter/widgets.dart';

/// Returns [dimension] grown by as much as the text scale grows [style].
///
/// Android scales large text less than small text, so scaling a dimension as
/// if it were a font size would leave a wide shape almost unscaled around text
/// that did grow.
double scaleWithText(
  BuildContext context,
  double dimension, {
  required TextStyle style,
}) {
  final fontSize = style.fontSize!;
  return dimension *
      MediaQuery.textScalerOf(context).scale(fontSize) /
      fontSize;
}
