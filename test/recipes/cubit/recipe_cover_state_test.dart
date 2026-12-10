import 'package:flutter_test/flutter_test.dart';
import 'package:membar/recipes/recipes.dart';

void main() {
  group('RecipeCoverState', () {
    const state = RecipeCoverState(
      keptFileName: 'kept.jpg',
      pickedPath: '/tmp/picked.jpg',
      status: RecipeCoverStatus.picking,
      failure: RecipeCoverFailure.other,
    );

    test('copyWith without arguments keeps every value', () {
      expect(state.copyWith(), state);
    });

    test('copyWith replaces only what it is given', () {
      expect(
        state.copyWith(failure: RecipeCoverFailure.none),
        const RecipeCoverState(
          keptFileName: 'kept.jpg',
          pickedPath: '/tmp/picked.jpg',
          status: RecipeCoverStatus.picking,
        ),
      );
    });

    test('hasPhoto is true with only a picked photo', () {
      expect(
        const RecipeCoverState(pickedPath: '/tmp/picked.jpg').hasPhoto,
        isTrue,
      );
    });
  });
}
