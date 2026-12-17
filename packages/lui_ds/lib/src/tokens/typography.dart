import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';

const _family = 'Inter';
const _package = 'lui_ds';

/// The type scale, set in Inter at 400 (regular) and 500 (medium).
///
/// Headings never go above 500. The styles carry no color. A component sets
/// its color role with `copyWith` rather than relying on the
/// `DefaultTextStyle` that `LuiTheme` provides, because an app can put its own
/// between the two: Membar's forui theme does until forui is removed.
class LuiTypography extends Equatable {
  /// Creates a type scale.
  const LuiTypography({
    required this.display,
    required this.title1,
    required this.title2,
    required this.title3,
    required this.headline,
    required this.bodyStrong,
    required this.bodyLarge,
    required this.body,
    required this.caption,
    required this.micro,
    required this.overline,
  });

  /// The scale read off `Membar.dc.html`. Letter spacing is the design's `em`
  /// value multiplied by the font size. Leading is split evenly above and
  /// below the glyphs, as CSS `line-height` does, so text sits where the
  /// design puts it.
  static const inter = LuiTypography(
    display: TextStyle(
      fontFamily: _family,
      package: _package,
      leadingDistribution: TextLeadingDistribution.even,
      fontSize: 30,
      height: 1.1,
      letterSpacing: 30 * -0.025,
      fontWeight: FontWeight.w500,
    ),
    title1: TextStyle(
      fontFamily: _family,
      package: _package,
      leadingDistribution: TextLeadingDistribution.even,
      fontSize: 27,
      height: 1.15,
      letterSpacing: 27 * -0.02,
      fontWeight: FontWeight.w500,
    ),
    title2: TextStyle(
      fontFamily: _family,
      package: _package,
      leadingDistribution: TextLeadingDistribution.even,
      fontSize: 24,
      height: 1.15,
      letterSpacing: 24 * -0.02,
      fontWeight: FontWeight.w500,
    ),
    title3: TextStyle(
      fontFamily: _family,
      package: _package,
      leadingDistribution: TextLeadingDistribution.even,
      fontSize: 21,
      height: 1.2,
      letterSpacing: 21 * -0.02,
      fontWeight: FontWeight.w500,
    ),
    headline: TextStyle(
      fontFamily: _family,
      package: _package,
      leadingDistribution: TextLeadingDistribution.even,
      fontSize: 19,
      height: 1.25,
      fontWeight: FontWeight.w500,
    ),
    bodyStrong: TextStyle(
      fontFamily: _family,
      package: _package,
      leadingDistribution: TextLeadingDistribution.even,
      fontSize: 15.5,
      height: 1.25,
      fontWeight: FontWeight.w500,
    ),
    bodyLarge: TextStyle(
      fontFamily: _family,
      package: _package,
      leadingDistribution: TextLeadingDistribution.even,
      fontSize: 15,
      height: 1.35,
      fontWeight: FontWeight.w400,
    ),
    body: TextStyle(
      fontFamily: _family,
      package: _package,
      leadingDistribution: TextLeadingDistribution.even,
      fontSize: 13.5,
      height: 1.5,
      fontWeight: FontWeight.w400,
    ),
    caption: TextStyle(
      fontFamily: _family,
      package: _package,
      leadingDistribution: TextLeadingDistribution.even,
      fontSize: 12,
      height: 1.4,
      fontWeight: FontWeight.w400,
    ),
    micro: TextStyle(
      fontFamily: _family,
      package: _package,
      leadingDistribution: TextLeadingDistribution.even,
      fontSize: 10.5,
      height: 1.2,
      fontWeight: FontWeight.w400,
    ),
    overline: TextStyle(
      fontFamily: _family,
      package: _package,
      leadingDistribution: TextLeadingDistribution.even,
      fontSize: 11,
      height: 1,
      letterSpacing: 11 * 0.12,
      fontWeight: FontWeight.w500,
    ),
  );

  /// Screen-level hero numbers and titles.
  final TextStyle display;

  /// The largest page title.
  final TextStyle title1;

  /// A page title.
  final TextStyle title2;

  /// A sheet or section title.
  final TextStyle title3;

  /// A card or row heading.
  final TextStyle headline;

  /// Emphasized body text, such as a row's primary label.
  final TextStyle bodyStrong;

  /// Body text that leads a screen.
  final TextStyle bodyLarge;

  /// Default body text.
  final TextStyle body;

  /// Supporting text under a control or row.
  final TextStyle caption;

  /// Tab labels and dense metadata.
  final TextStyle micro;

  /// Section labels. [TextStyle] cannot change case, so the widget that sets
  /// it uppercases the string itself.
  final TextStyle overline;

  /// Returns a copy with the given styles replaced.
  LuiTypography copyWith({
    TextStyle? display,
    TextStyle? title1,
    TextStyle? title2,
    TextStyle? title3,
    TextStyle? headline,
    TextStyle? bodyStrong,
    TextStyle? bodyLarge,
    TextStyle? body,
    TextStyle? caption,
    TextStyle? micro,
    TextStyle? overline,
  }) {
    return LuiTypography(
      display: display ?? this.display,
      title1: title1 ?? this.title1,
      title2: title2 ?? this.title2,
      title3: title3 ?? this.title3,
      headline: headline ?? this.headline,
      bodyStrong: bodyStrong ?? this.bodyStrong,
      bodyLarge: bodyLarge ?? this.bodyLarge,
      body: body ?? this.body,
      caption: caption ?? this.caption,
      micro: micro ?? this.micro,
      overline: overline ?? this.overline,
    );
  }

  /// Interpolates every style from this scale towards [other] by [t].
  LuiTypography lerp(LuiTypography other, double t) {
    if (identical(this, other)) return this;
    TextStyle s(TextStyle a, TextStyle b) => TextStyle.lerp(a, b, t)!;
    return LuiTypography(
      display: s(display, other.display),
      title1: s(title1, other.title1),
      title2: s(title2, other.title2),
      title3: s(title3, other.title3),
      headline: s(headline, other.headline),
      bodyStrong: s(bodyStrong, other.bodyStrong),
      bodyLarge: s(bodyLarge, other.bodyLarge),
      body: s(body, other.body),
      caption: s(caption, other.caption),
      micro: s(micro, other.micro),
      overline: s(overline, other.overline),
    );
  }

  @override
  List<Object> get props => [
    display,
    title1,
    title2,
    title3,
    headline,
    bodyStrong,
    bodyLarge,
    body,
    caption,
    micro,
    overline,
  ];
}
