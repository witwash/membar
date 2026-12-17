import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

class _ThemeReader extends StatelessWidget {
  const _ThemeReader({required this.onRead});

  final ValueChanged<LuiThemeData> onRead;

  @override
  Widget build(BuildContext context) {
    onRead(context.luiTheme);
    return const SizedBox();
  }
}

void main() {
  group(LuiTheme, () {
    group('of', () {
      testWidgets('returns the closest theme', (tester) async {
        late LuiThemeData read;
        await tester.pumpWidget(
          LuiTheme(
            data: const LuiThemeData.light(),
            child: LuiTheme(
              data: const LuiThemeData.dark(),
              child: Builder(
                builder: (context) {
                  read = LuiTheme.of(context);
                  return const SizedBox();
                },
              ),
            ),
          ),
        );

        expect(read, equals(const LuiThemeData.dark()));
      });

      testWidgets('throws when there is no theme above', (tester) async {
        await tester.pumpWidget(_ThemeReader(onRead: (_) {}));

        expect(
          tester.takeException(),
          isA<FlutterError>().having(
            (e) => e.message,
            'message',
            contains('no LuiTheme above it'),
          ),
        );
      });
    });

    group('luiTheme', () {
      testWidgets('reads the same theme as of', (tester) async {
        late LuiThemeData read;
        await tester.pumpWidget(
          LuiTheme(
            data: const LuiThemeData.light(),
            child: _ThemeReader(onRead: (theme) => read = theme),
          ),
        );

        expect(read, equals(const LuiThemeData.light()));
      });
    });

    testWidgets('sets the body style in the text role as the default', (
      tester,
    ) async {
      await tester.pumpWidget(
        const LuiTheme(
          data: LuiThemeData.dark(),
          child: Text('Negroni', textDirection: TextDirection.ltr),
        ),
      );

      final style = DefaultTextStyle.of(tester.element(find.text('Negroni')))
          .style;
      expect(
        style,
        equals(LuiTypography.inter.body.copyWith(color: LuiColors.dark.text)),
      );
    });

    testWidgets('rebuilds dependents only when the data changes', (
      tester,
    ) async {
      final reads = <LuiThemeData>[];
      final dependent = _ThemeReader(onRead: reads.add);

      Future<void> pumpWith(LuiThemeData data) =>
          tester.pumpWidget(LuiTheme(data: data, child: dependent));

      await pumpWith(const LuiThemeData.dark());
      await pumpWith(const LuiThemeData.dark().copyWith());
      await pumpWith(const LuiThemeData.light());

      expect(reads, equals(const [LuiThemeData.dark(), LuiThemeData.light()]));
    });

    testWidgets('is carried across by $InheritedTheme.capture', (tester) async {
      late CapturedThemes captured;
      await tester.pumpWidget(
        LuiTheme(
          data: const LuiThemeData.light(),
          child: Builder(
            builder: (context) {
              captured = InheritedTheme.capture(from: context, to: null);
              return const SizedBox();
            },
          ),
        ),
      );

      late LuiThemeData read;
      await tester.pumpWidget(
        captured.wrap(
          Builder(
            builder: (context) {
              read = context.luiTheme;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(read, equals(const LuiThemeData.light()));
    });
  });
}
