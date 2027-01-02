import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:lui_ds/lui_ds.dart';

/// A [LuiIconButton] for the suffix of a tile in an [FTileGroup].
///
/// The group gives a press to the deepest [FTappable] under it by geometry,
/// and a [LuiIconButton] is not one. On its own, holding it would press the
/// tile instead. The [FTappable] behind it takes the press from the tile, and
/// answers a slow press, which the group claims before the button can.
///
/// While [onPressed] is null the tile gets the press, as it does behind a
/// disabled forui button.
class TileIconButton extends StatelessWidget {
  /// Creates a button that shows [icon] and reads as [semanticLabel].
  const TileIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    super.key,
  });

  /// See [LuiIconButton.icon].
  final IconData icon;

  /// See [LuiIconButton.semanticLabel].
  final String semanticLabel;

  /// See [LuiIconButton.onPressed].
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: ExcludeFocus(
            child: ExcludeSemantics(
              child: FTappable.static(
                onPress: onPressed,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
        LuiIconButton(
          icon: icon,
          semanticLabel: semanticLabel,
          onPressed: onPressed,
        ),
      ],
    );
  }
}
