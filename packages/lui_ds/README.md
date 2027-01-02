# lui_ds

Membar's design system. Its look comes from the Claude Design export in
`docs/design/` (`Membar.dc.html` and the Nocturne base it extends). It is built
on `package:flutter/widgets.dart` only: no Material, no Cupertino, no forui.

## Usage

Wrap the app in a `LuiTheme` and read it with `context.luiTheme`:

```dart
LuiTheme(
  data: brightness == Brightness.dark
      ? const LuiThemeData.dark()
      : const LuiThemeData.light(),
  child: child,
);

final theme = context.luiTheme;
Text(
  'Negroni',
  style: theme.typography.headline.copyWith(color: theme.colors.text),
);
```

`LuiTheme` also sets the `DefaultTextStyle` (Inter, `body`, the `text` role),
which `WidgetsApp` does not provide.

## Token layers

- **Ramps** (`src/tokens/ramps.dart`, not exported): the raw accent, neutral,
  success and danger steps.
- **Roles** (`LuiColors`): what a color is for, such as `surface`,
  `textMuted` or `accentBorder`. Components read roles, never ramps.
  `LuiColors.dark` is transcribed from the design; `LuiColors.light` is
  derived from it.
- **Type** (`LuiTypography`): Inter 400 and 500, colorless, so the caller sets
  the color role with `copyWith`.
- **Elevation** (`LuiShadows`): a 1px ring plus an ambient shadow.
- **Spacing and radii** (`LuiSpacing`, `LuiRadii`): constants named against
  an 8dp base (`spacing150` = 12). `LuiInsets` names the padding of a whole
  surface, such as a sheet or a dialog.

Components never read `Brightness`: a theme is a mapping of roles, and dark and
light are two such mappings. `tool/verify.sh` and CI enforce this, along with
the ban on Material, Cupertino and forui imports.

## Deviation from VGV's ui-package guidance

VGV's ui-package guidance builds a design system on Material, with tokens in a
`ThemeExtension`. `lui_ds` does not: Membar wants a design system it fully
owns, with no Material defaults showing through and none to override (#26).
The cost is that focus, semantics, tap targets and overlays are this package's
job, so every component ships with accessibility tests.

Every other VGV convention is kept:

- `copyWith` and `lerp` on every theme class
- a context accessor (`context.luiTheme`)
- a barrel over a private `src/`
- one widget per file
- the `Lui` prefix
- dartdoc on every public member
- a widget test per widget
- a Widgetbook use case per widget

## Gallery

`widgetbook/` is a Widgetbook app that shows every token and component in
the Dark and Light themes, at 1× to 2× text scale. Run it with:

```sh
cd packages/lui_ds/widgetbook
flutter pub get
flutter pub run build_runner build
flutter run -d chrome
```

A use case is a function annotated with `@widgetbook.UseCase`, under
`widgetbook/lib/widgetbook/use_cases/`. After adding or renaming one, rerun
`build_runner` and commit the regenerated `widgetbook.directories.g.dart`.
CI fails when that file is stale. Each foundations page lists its tokens by
hand, so adding or renaming a token means adding it to its page too.
`widgetbook/test/widgetbook_test.dart` opens every generated use case through
the gallery's own shell, in both themes at 1× and 2×, so a new use case is
covered as soon as it is generated.

The gallery's own code imports only the widgets layer, like `lui_ds` itself,
and the purity check enforces it.

## Interaction

Every pressable component is built on `LuiInteractive`, which handles taps,
Enter and Space, hover, focus, button semantics and a 48×48 hit area
(`LuiTapTarget`). Its builder gets the current `WidgetState`s and draws the
visual, wrapped in a `LuiFocusRing` that shows while `focused` is among them.

`statesController` puts a component in a state nothing is causing, which is how
the gallery shows every state at once.

## Strings

`lui_ds` has no strings of its own. A component that needs a label, such as a
semantic label for an icon button, takes it as a required parameter, and the
app passes it from its ARB files.

## Icons

`LuiIcons` holds the Phosphor icons Membar uses, in the regular weight, as
plain `IconData` for the widgets-layer `Icon`:

```dart
const Icon(LuiIcons.plus);
```

The font is vendored rather than taken from `phosphor_flutter`, whose last
release subclasses `IconData` and imports Material, so it does not build on
Flutter 3.50. To add an icon, copy its codepoint from `src/regular/style.css`
in `@phosphor-icons/web` 2.1.2, then add the constant to `LuiIcons` and to
`LuiIcons.byName`, which the gallery page and the test read. The test compares
each codepoint with that stylesheet, kept in `test/fixtures/`, so replace the
stylesheet whenever the font is updated.

## Fonts

Inter 4.1 Regular and Medium are bundled in `assets/fonts/` under the SIL Open
Font License 1.1 (`assets/fonts/OFL.txt`).

Phosphor 2.1.2 Regular (`assets/fonts/Phosphor-Regular.ttf`, from
`@phosphor-icons/web`) is bundled under the MIT License
(`assets/fonts/Phosphor-LICENSE.txt`). Release builds tree-shake it to the
icons the app uses.
