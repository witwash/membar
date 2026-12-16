/// Corner radii, named against an 8dp base like `LuiSpacing`.
abstract final class LuiRadii {
  /// 4dp.
  static const double radius50 = 4;

  /// 6dp. Tags.
  static const double radius75 = 6;

  /// 8dp. Buttons, chips and inputs.
  static const double radius100 = 8;

  /// 12dp. Answer rows and banners.
  static const double radius150 = 12;

  /// 14dp. Cards and sheets.
  static const double radius175 = 14;

  /// A pill or circle: larger than any side it rounds, so the shape clamps it
  /// to half that side. The avatar and the score ring.
  static const double radiusFull = 9999;
}
