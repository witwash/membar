import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:membar/recipes/recipes.dart';

/// A recipe's cover photo, center-filled and clipped to the placeholder's
/// rounded square, or [RecipePlaceholderImage] when there is no photo or its
/// file cannot be read.
class RecipeImage extends StatelessWidget {
  /// Creates a [RecipeImage] of the file at [path], [size] logical pixels
  /// square.
  const RecipeImage({
    required this.path,
    required this.semanticLabel,
    this.size = 48,
    this.excludeFromSemantics = false,
    super.key,
  });

  /// The absolute path of the photo, or null when the recipe has none.
  final String? path;

  /// What a screen reader says for the photo.
  final String semanticLabel;

  /// The width and height of the slot, in logical pixels.
  final double size;

  /// Whether the photo is left out of the semantics tree, for a parent that
  /// already names the recipe. The placeholder keeps its own label.
  final bool excludeFromSemantics;

  @override
  Widget build(BuildContext context) {
    final path = this.path;
    if (path == null) return RecipePlaceholderImage(size: size);

    return ClipRRect(
      borderRadius: BorderRadius.circular(LuiRadii.radius100),
      child: Image(
        image: _CoverSizedImage(
          FileImage(File(path)),
          (size * MediaQuery.devicePixelRatioOf(context)).round(),
        ),
        width: size,
        height: size,
        fit: BoxFit.cover,
        semanticLabel: semanticLabel,
        excludeFromSemantics: excludeFromSemantics,
        errorBuilder: (_, _, _) => RecipePlaceholderImage(size: size),
      ),
    );
  }
}

/// Decodes [image] so its shorter side is [target] pixels, never larger than
/// the file.
///
/// Decoding at the slot's size keeps a list of thumbnails from holding
/// full-size photos in memory. `ResizeImage` with a width alone would size a
/// landscape photo by its longer side, leaving `BoxFit.cover` to upscale it.
@immutable
class _CoverSizedImage extends ImageProvider<_CoverSizedKey> {
  const _CoverSizedImage(this.image, this.target);

  final ImageProvider image;

  final int target;

  @override
  Future<_CoverSizedKey> obtainKey(ImageConfiguration configuration) =>
      // A SynchronousFuture stays synchronous through then, so a cached photo
      // paints on the first frame instead of flickering in a list.
      image.obtainKey(configuration).then((key) => _CoverSizedKey(key, target));

  @override
  ImageStreamCompleter loadImage(
    _CoverSizedKey key,
    ImageDecoderCallback decode,
  ) {
    Future<ui.Codec> decodeCover(
      ui.ImmutableBuffer buffer, {
      ui.TargetImageSizeCallback? getTargetSize,
    }) => decode(
      buffer,
      getTargetSize: (width, height) {
        final shorter = math.min(width, height);
        if (shorter <= target) return const ui.TargetImageSize();
        final scale = target / shorter;
        return ui.TargetImageSize(
          width: (width * scale).round(),
          height: (height * scale).round(),
        );
      },
    );

    return image.loadImage(key.imageKey, decodeCover);
  }
}

@immutable
class _CoverSizedKey {
  const _CoverSizedKey(this.imageKey, this.target);

  final Object imageKey;

  final int target;

  @override
  bool operator ==(Object other) =>
      other is _CoverSizedKey &&
      other.imageKey == imageKey &&
      other.target == target;

  @override
  int get hashCode => Object.hash(imageKey, target);
}
