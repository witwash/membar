import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lui_ds/lui_ds.dart';

import '../../../helpers/contrast.dart';
import '../../../helpers/pump_lui.dart';

void main() {
  group(LuiBanner, () {
    const banners = {
      'neutral': LuiBanner.neutral(
        title: 'Title',
        icon: LuiIcons.bookOpen,
        message: 'Message',
      ),
      'success': LuiBanner.success(title: 'Title', message: 'Message'),
      'danger': LuiBanner.danger(title: 'Title', message: 'Message'),
    };

    testWidgets('announces its title and message as one live region', (
      tester,
    ) async {
      await tester.pumpLui(banners['danger']!);

      expect(
        tester.getSemantics(find.text('Title')),
        isSemantics(label: 'Title\nMessage', isLiveRegion: true),
      );
    });

    for (final MapEntry(key: themeName, value: theme) in luiThemes.entries) {
      final colors = theme.colors;
      for (final (name, :foreground, :fill, :border) in [
        (
          'neutral',
          foreground: colors.text,
          fill: colors.text.withValues(alpha: 0.06),
          border: colors.borderStrong,
        ),
        (
          'success',
          foreground: colors.successText,
          fill: colors.successTint,
          border: colors.successStrong,
        ),
        (
          'danger',
          foreground: colors.dangerText,
          fill: colors.dangerTint,
          border: colors.danger,
        ),
      ]) {
        testWidgets('$name is drawn in its own colors in $themeName', (
          tester,
        ) async {
          await tester.pumpLui(banners[name]!, theme: theme);

          final container = tester.widget<Container>(find.byType(Container));
          final decoration = container.decoration! as BoxDecoration;
          expect(decoration.color, equals(fill));
          expect(decoration.border, equals(Border.all(color: border)));
          expect(
            tester.widget<Text>(find.text('Title')).style!.color,
            equals(foreground),
          );
          expect(
            tester.widget<Icon>(find.byType(Icon)).color,
            equals(foreground),
          );
        });
      }
    }

    testWidgets('leaves out a message it was not given', (tester) async {
      await tester.pumpLui(const LuiBanner.danger(title: 'Title'));

      expect(
        tester.getSemantics(find.text('Title')),
        isSemantics(label: 'Title', isLiveRegion: true),
      );
    });

    for (final (name, icon) in [
      ('neutral', LuiIcons.bookOpen),
      ('success', LuiIcons.checkCircle),
      ('danger', LuiIcons.warningCircle),
    ]) {
      testWidgets('$name shows its icon', (tester) async {
        await tester.pumpLui(banners[name]!);

        expect(find.byIcon(icon), findsOneWidget);
      });
    }

    testWidgets('is only as tall as its text', (tester) async {
      await tester.pumpLui(const LuiBanner.danger(title: 'Title'));

      expect(tester.getSize(find.byType(LuiBanner)).height, lessThan(60));
    });

    testWidgets('fits a narrow screen at 200% text', (tester) async {
      await tester.pumpLui(
        SingleChildScrollView(
          child: SizedBox(
            width: 280,
            child: LuiBanner.danger(
              title: 'The recipe could not be saved. ' * 2,
              message: 'Check your connection and try again.',
            ),
          ),
        ),
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
    });

    for (final MapEntry(key: themeName, value: theme) in luiThemes.entries) {
      for (final MapEntry(key: name, value: banner) in banners.entries) {
        testWidgets('$name is readable on every surface in $themeName', (
          tester,
        ) async {
          await tester.pumpLui(banner, theme: theme);

          final container = tester.widget<Container>(find.byType(Container));
          final fill = (container.decoration! as BoxDecoration).color!;
          for (final ground in [
            theme.colors.background,
            theme.colors.surface,
            theme.colors.surfaceSunken,
          ]) {
            final behind = Color.alphaBlend(fill, ground);
            for (final text in ['Title', 'Message']) {
              final color = tester.widget<Text>(find.text(text)).style!.color!;
              expect(
                contrast(color, behind),
                greaterThanOrEqualTo(4.5),
                reason: '$text on $ground',
              );
            }
          }
        });
      }
    }
  });
}
