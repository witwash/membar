import 'package:flutter/widgets.dart';
import 'package:lui_ds/src/icons/icons.dart';
import 'package:lui_ds/src/theme/theme.dart';
import 'package:lui_ds/src/tokens/colors.dart';
import 'package:lui_ds/src/tokens/radii.dart';
import 'package:lui_ds/src/tokens/spacing.dart';

enum _BannerTone { neutral, success, danger }

/// An inline message that reports how something went, in place.
///
/// It is a live region, so a screen reader announces it when it appears.
class LuiBanner extends StatelessWidget {
  /// Creates a banner for an outcome that is neither good nor an error, such
  /// as a missed quiz answer.
  const LuiBanner.neutral({
    required this.title,
    required this.icon,
    this.message,
    super.key,
  }) : _tone = _BannerTone.neutral;

  /// Creates a banner for something that went well.
  const LuiBanner.success({required this.title, this.message, super.key})
    : _tone = _BannerTone.success,
      icon = LuiIcons.checkCircle;

  /// Creates a banner for something that failed.
  const LuiBanner.danger({required this.title, this.message, super.key})
    : _tone = _BannerTone.danger,
      icon = LuiIcons.warningCircle;

  /// What happened.
  final String title;

  /// More about it, under [title].
  final String? message;

  /// The icon before [title]. It is decoration, so [title] says what it means.
  final IconData icon;

  final _BannerTone _tone;

  static const double _iconSize = 20;
  static const double _neutralWash = 0.06;

  @override
  Widget build(BuildContext context) {
    final theme = context.luiTheme;
    final colors = theme.colors;
    final (:foreground, :fill, :border) = _colors(colors);

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(LuiSpacing.spacing175),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(LuiRadii.radius150),
          border: Border.all(color: border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: LuiSpacing.spacing150,
          children: [
            Icon(
              icon,
              size: _iconSize,
              color: foreground,
              applyTextScaling: true,
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: LuiSpacing.spacing50,
                children: [
                  Text(
                    title,
                    style: theme.typography.bodyLarge.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (message case final message?)
                    Text(
                      message,
                      style: theme.typography.body.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  ({Color foreground, Color fill, Color border}) _colors(LuiColors colors) =>
      switch (_tone) {
        _BannerTone.neutral => (
          foreground: colors.text,
          fill: colors.text.withValues(alpha: _neutralWash),
          border: colors.borderStrong,
        ),
        _BannerTone.success => (
          foreground: colors.successText,
          fill: colors.successTint,
          border: colors.successStrong,
        ),
        _BannerTone.danger => (
          foreground: colors.dangerText,
          fill: colors.dangerTint,
          border: colors.danger,
        ),
      };
}
