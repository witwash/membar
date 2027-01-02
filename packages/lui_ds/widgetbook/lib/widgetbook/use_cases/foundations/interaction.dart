import 'package:flutter/widgets.dart';
import 'package:lui_ds/lui_ds.dart';
import 'package:lui_ds_widgetbook/widgetbook/widgets/widgets.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _visualSize = 24.0;

/// A bare interactive area that names the states it is in: hover it, press
/// it, or focus it with Tab.
@widgetbook.UseCase(
  name: 'live states',
  type: LuiInteractive,
  path: '[Foundations]',
)
Widget interactiveStates(BuildContext context) {
  final theme = context.luiTheme;
  Widget visual(BuildContext context, Set<WidgetState> states) => Container(
    padding: const EdgeInsets.all(LuiSpacing.spacing200),
    decoration: BoxDecoration(
      color: theme.colors.surface,
      borderRadius: BorderRadius.circular(LuiRadii.radius100),
      boxShadow: theme.shadows.sm,
    ),
    child: Text(
      states.isEmpty ? 'rest' : states.map((state) => state.name).join(', '),
    ),
  );

  return FoundationPage(
    title: 'Interactive',
    children: [
      Sample(
        name: 'enabled',
        child: LuiInteractive(onPressed: () {}, builder: visual),
      ),
      Sample(
        name: 'busy',
        child: LuiInteractive(onPressed: () {}, busy: true, builder: visual),
      ),
      Sample(
        name: 'disabled',
        child: LuiInteractive(onPressed: null, builder: visual),
      ),
    ],
  );
}

/// A small visual inside the 48dp area it reserves, tinted to show it.
@widgetbook.UseCase(name: 'hit area', type: LuiTapTarget, path: '[Foundations]')
Widget tapTarget(BuildContext context) {
  final colors = context.luiTheme.colors;
  return FoundationPage(
    title: 'Tap target',
    children: [
      Sample(
        name: '${formatNumber(_visualSize)}dp visual',
        child: ColoredBox(
          color: colors.accentTint,
          child: LuiTapTarget(
            child: Container(
              width: _visualSize,
              height: _visualSize,
              color: colors.accentMark,
            ),
          ),
        ),
      ),
    ],
  );
}

/// The focus ring, shown and hidden.
@widgetbook.UseCase(
  name: 'visibility',
  type: LuiFocusRing,
  path: '[Foundations]',
)
Widget focusRing(BuildContext context) {
  final theme = context.luiTheme;
  return FoundationPage(
    title: 'Focus ring',
    children: [
      for (final visible in [true, false])
        Sample(
          name: visible ? 'visible' : 'hidden',
          child: LuiFocusRing(
            visible: visible,
            borderRadius: LuiRadii.radius100,
            child: Container(
              width: 96,
              height: 48,
              decoration: BoxDecoration(
                color: theme.colors.surface,
                borderRadius: BorderRadius.circular(LuiRadii.radius100),
                boxShadow: theme.shadows.sm,
              ),
            ),
          ),
        ),
    ],
  );
}
