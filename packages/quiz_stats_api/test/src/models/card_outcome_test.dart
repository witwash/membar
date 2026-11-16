import 'package:quiz_stats_api/quiz_stats_api.dart';
import 'package:test/test.dart';

void main() {
  group('CardOutcome', () {
    final answeredAt = DateTime(2026, 11, 16, 9);

    CardOutcome build({
      String recipeId = 'r1',
      bool remembered = true,
      DateTime? at,
    }) => CardOutcome(
      recipeId: recipeId,
      remembered: remembered,
      answeredAt: at ?? answeredAt,
    );

    test('supports value equality', () {
      expect(build(), equals(build()));
    });

    test('props are recipe id, remembered and answered at', () {
      expect(build().props, equals(['r1', true, answeredAt]));
    });

    test('tells outcomes apart by every field', () {
      expect(build(), isNot(equals(build(recipeId: 'r2'))));
      expect(build(), isNot(equals(build(remembered: false))));
      expect(build(), isNot(equals(build(at: DateTime(2026, 11, 17)))));
    });
  });
}
