import 'dart:ui';

/// The WCAG 2 contrast ratio between two opaque colors.
double contrast(Color a, Color b) {
  final [lighter, darker] = [a.computeLuminance(), b.computeLuminance()]
    ..sort((x, y) => y.compareTo(x));
  return (lighter + 0.05) / (darker + 0.05);
}
