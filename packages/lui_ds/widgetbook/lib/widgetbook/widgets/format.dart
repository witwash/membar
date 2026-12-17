import 'package:flutter/widgets.dart';

/// Formats [value] without a trailing `.0`: `14`, but `15.5`.
String formatNumber(double value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toString();

/// Formats [color] as `#RRGGBB`, followed by its opacity when it has one:
/// `#F2761E 14%`.
String formatColor(Color color) {
  final argb = color.toARGB32();
  final rgb = (argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
  final alpha = argb >>> 24;
  final hex = '#${rgb.toUpperCase()}';
  return alpha == 0xFF ? hex : '$hex ${(alpha / 0xFF * 100).round()}%';
}
