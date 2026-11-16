import 'dart:convert';

import 'package:quiz_stats_api/quiz_stats_api.dart';
import 'package:test/test.dart';

void main() {
  group('RecentAnswer', () {
    final answeredAt = DateTime(2026, 11, 16, 9, 30);

    test('supports value equality', () {
      expect(
        RecentAnswer(remembered: true, answeredAt: answeredAt),
        equals(RecentAnswer(remembered: true, answeredAt: answeredAt)),
      );
      expect(
        RecentAnswer(remembered: true, answeredAt: answeredAt),
        isNot(equals(RecentAnswer(remembered: false, answeredAt: answeredAt))),
      );
    });

    test('round-trips through a JSON string', () {
      final answer = RecentAnswer(remembered: false, answeredAt: answeredAt);

      final decoded = RecentAnswer.fromJson(
        json.decode(json.encode(answer.toJson())) as Map<String, dynamic>,
      );

      expect(decoded, equals(answer));
    });
  });
}
