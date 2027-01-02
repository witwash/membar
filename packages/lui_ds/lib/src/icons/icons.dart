import 'package:flutter/widgets.dart';

const _family = 'Phosphor';
const _package = 'lui_ds';

/// The Phosphor icons Membar uses, in the regular weight.
///
/// Only the regular font is bundled. To add an icon, take its codepoint from
/// `src/regular/style.css` in the `@phosphor-icons/web` release the font came
/// from (2.1.2), name the constant after the icon in camelCase, and add it to
/// [byName].
abstract final class LuiIcons {
  /// `arrow-down`.
  static const arrowDown = IconData(
    0xe03e,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// `arrow-left`.
  static const arrowLeft = IconData(
    0xe058,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// `arrow-up`.
  static const arrowUp = IconData(
    0xe08e,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// `arrows-down-up`.
  static const arrowsDownUp = IconData(
    0xe098,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// `book-open`.
  static const bookOpen = IconData(
    0xe0e6,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// `camera`.
  static const camera = IconData(
    0xe10e,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// `caret-up-down`.
  static const caretUpDown = IconData(
    0xe140,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// `carrot`.
  static const carrot = IconData(
    0xed38,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// `check`.
  static const check = IconData(
    0xe182,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// `check-circle`.
  static const checkCircle = IconData(
    0xe184,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// `image`.
  static const image = IconData(
    0xe2ca,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// `magnifying-glass`.
  static const magnifyingGlass = IconData(
    0xe30c,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// `pencil-simple`.
  static const pencilSimple = IconData(
    0xe3b4,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// `plus`.
  static const plus = IconData(
    0xe3d4,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// `stack`.
  static const stack = IconData(
    0xe466,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// `trash`.
  static const trash = IconData(
    0xe4a6,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// `warning-circle`.
  static const warningCircle = IconData(
    0xe4e2,
    fontFamily: _family,
    fontPackage: _package,
  );

  /// `x`.
  static const x = IconData(0xe4f6, fontFamily: _family, fontPackage: _package);

  /// Every icon above, by its constant's name.
  static const Map<String, IconData> byName = {
    'arrowDown': arrowDown,
    'arrowLeft': arrowLeft,
    'arrowUp': arrowUp,
    'arrowsDownUp': arrowsDownUp,
    'bookOpen': bookOpen,
    'camera': camera,
    'caretUpDown': caretUpDown,
    'carrot': carrot,
    'check': check,
    'checkCircle': checkCircle,
    'image': image,
    'magnifyingGlass': magnifyingGlass,
    'pencilSimple': pencilSimple,
    'plus': plus,
    'stack': stack,
    'trash': trash,
    'warningCircle': warningCircle,
    'x': x,
  };
}
