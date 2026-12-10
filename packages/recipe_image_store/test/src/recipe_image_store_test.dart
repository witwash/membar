import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:recipe_image_store/recipe_image_store.dart';
import 'package:test/test.dart';

void main() {
  group(RecipeImageStore, () {
    late Directory root;
    late Directory directory;
    late RecipeImageStore store;
    late File source;

    setUp(() {
      root = Directory.systemTemp.createTempSync('recipe_image_store_test');
      addTearDown(() => root.deleteSync(recursive: true));
      directory = Directory(p.join(root.path, 'recipe_images'));
      store = RecipeImageStore(directory: directory);
      source = File(p.join(root.path, 'picked.jpg'))
        ..writeAsBytesSync([1, 2, 3]);
    });

    test('exposes its directory', () {
      expect(store.directory, same(directory));
    });

    group('save', () {
      test('creates the directory and copies the bytes in', () async {
        final fileName = await store.save(source.path);

        final stored = File(p.join(directory.path, fileName));
        expect(stored.readAsBytesSync(), equals([1, 2, 3]));
      });

      test('keeps the extension', () async {
        expect(p.extension(await store.save(source.path)), equals('.jpg'));
      });

      test(
        'returns a distinct name for each save of the same source',
        () async {
          final first = await store.save(source.path);
          final second = await store.save(source.path);

          expect(first, isNot(equals(second)));
          expect(directory.listSync(), hasLength(2));
        },
      );

      test('throws a $FileSystemException for a missing source', () async {
        await expectLater(
          store.save(p.join(root.path, 'gone.jpg')),
          throwsA(isA<FileSystemException>()),
        );
      });
    });

    group('delete', () {
      test('removes the file', () async {
        final fileName = await store.save(source.path);

        await store.delete(fileName);

        expect(File(p.join(directory.path, fileName)).existsSync(), isFalse);
      });

      test('completes for a file that is already gone', () async {
        await expectLater(store.delete('gone.jpg'), completes);
      });

      test('deletes nothing outside its directory', () async {
        final outside = File(p.join(root.path, 'outside.jpg'))
          ..writeAsBytesSync([1]);
        directory.createSync();

        await store.delete('../outside.jpg');

        expect(outside.existsSync(), isTrue);
      });
    });
  });
}
