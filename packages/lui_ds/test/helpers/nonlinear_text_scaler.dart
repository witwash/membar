import 'package:flutter/widgets.dart';

/// Doubles text below 20 and leaves larger text alone, an exaggerated version
/// of how Android scales fonts at large settings.
class NonlinearTextScaler extends TextScaler {
  const NonlinearTextScaler();

  @override
  double scale(double fontSize) => fontSize < 20 ? fontSize * 2 : fontSize;

  @override
  double get textScaleFactor => 2;
}
