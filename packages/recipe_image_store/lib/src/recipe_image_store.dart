import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

/// {@template recipe_image_store}
/// Keeps recipe cover photo files in [directory].
///
/// Every file is stored under a fresh name, so a replaced photo never shares a
/// path with the one before it and no image cache can show the old one.
/// {@endtemplate}
class RecipeImageStore {
  /// {@macro recipe_image_store}
  RecipeImageStore({required this.directory});

  /// Where the photo files live. Created on the first [save].
  final Directory directory;

  /// Copies the file at [sourcePath] in under a fresh `<uuid><ext>` name and
  /// returns that name.
  ///
  /// Throws a [FileSystemException] when the copy fails.
  Future<String> save(String sourcePath) async {
    await directory.create(recursive: true);
    final fileName = '${const Uuid().v4()}${p.extension(sourcePath)}';
    await File(sourcePath).copy(p.join(directory.path, fileName));
    return fileName;
  }

  /// Deletes the file stored as [fileName]. A file that is already gone is
  /// not an error.
  ///
  /// A name that resolves outside [directory], such as one a corrupt recipe
  /// blob carries, deletes nothing.
  ///
  /// Throws a [FileSystemException] when the delete fails.
  Future<void> delete(String fileName) async {
    final path = p.join(directory.path, fileName);
    if (!p.isWithin(directory.path, path)) return;
    final file = File(path);
    if (file.existsSync()) await file.delete();
  }
}
