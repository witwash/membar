import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:membar/ui/ui.dart';

import '../helpers/helpers.dart';

void main() {
  group('FailureBanner', () {
    testWidgets('renders the message it was given', (tester) async {
      await tester.pumpApp(const FailureBanner('Nope.'));

      expect(find.text('Nope.'), findsOneWidget);
    });

    testWidgets('is drawn as an error', (tester) async {
      await tester.pumpApp(const FailureBanner('Nope.'));

      expect(find.byIcon(LuiIcons.warningCircle), findsOneWidget);
    });

    testWidgets('announces the message as a live region', (tester) async {
      await tester.pumpApp(const FailureBanner('Nope.'));

      expect(
        tester.getSemantics(find.text('Nope.')),
        isSemantics(label: 'Nope.', isLiveRegion: true),
      );
    });
  });
}
