import 'package:flutter_test/flutter_test.dart';
import 'package:membar/ui/ui.dart';

import '../helpers/helpers.dart';

void main() {
  group(SectionTitle, () {
    testWidgets('renders its title in upper case', (tester) async {
      await tester.pumpApp(const SectionTitle('Quiz stats'));

      expect(find.text('QUIZ STATS'), findsOneWidget);
    });

    testWidgets('is announced as a heading, in its usual case', (tester) async {
      await tester.pumpApp(const SectionTitle('Quiz stats'));

      expect(
        tester.getSemantics(find.byType(SectionTitle)),
        isSemantics(label: 'Quiz stats', isHeader: true),
      );
    });
  });
}
