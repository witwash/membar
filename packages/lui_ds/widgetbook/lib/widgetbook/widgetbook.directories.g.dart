// dart format width=80
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering

// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AppGenerator
// **************************************************************************

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:lui_ds_widgetbook/widgetbook/use_cases/foundations/color_roles.dart'
    as _lui_ds_widgetbook_widgetbook_use_cases_foundations_color_roles;
import 'package:lui_ds_widgetbook/widgetbook/use_cases/foundations/icons.dart'
    as _lui_ds_widgetbook_widgetbook_use_cases_foundations_icons;
import 'package:lui_ds_widgetbook/widgetbook/use_cases/foundations/radii.dart'
    as _lui_ds_widgetbook_widgetbook_use_cases_foundations_radii;
import 'package:lui_ds_widgetbook/widgetbook/use_cases/foundations/shadows.dart'
    as _lui_ds_widgetbook_widgetbook_use_cases_foundations_shadows;
import 'package:lui_ds_widgetbook/widgetbook/use_cases/foundations/spacing.dart'
    as _lui_ds_widgetbook_widgetbook_use_cases_foundations_spacing;
import 'package:lui_ds_widgetbook/widgetbook/use_cases/foundations/typography.dart'
    as _lui_ds_widgetbook_widgetbook_use_cases_foundations_typography;
import 'package:widgetbook/widgetbook.dart' as _widgetbook;

final directories = <_widgetbook.WidgetbookNode>[
  _widgetbook.WidgetbookCategory(
    name: 'Foundations',
    children: [
      _widgetbook.WidgetbookComponent(
        name: 'LuiColors',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'roles',
            builder:
                _lui_ds_widgetbook_widgetbook_use_cases_foundations_color_roles
                    .colorRoles,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'LuiIcons',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'icons',
            builder:
                _lui_ds_widgetbook_widgetbook_use_cases_foundations_icons.icons,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'LuiInsets',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'insets',
            builder: _lui_ds_widgetbook_widgetbook_use_cases_foundations_spacing
                .spacingInsets,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'LuiRadii',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'radii',
            builder: _lui_ds_widgetbook_widgetbook_use_cases_foundations_radii
                .cornerRadii,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'LuiShadows',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'elevations',
            builder: _lui_ds_widgetbook_widgetbook_use_cases_foundations_shadows
                .elevations,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'LuiSpacing',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'steps',
            builder: _lui_ds_widgetbook_widgetbook_use_cases_foundations_spacing
                .spacingSteps,
          ),
        ],
      ),
      _widgetbook.WidgetbookComponent(
        name: 'LuiTypography',
        useCases: [
          _widgetbook.WidgetbookUseCase(
            name: 'scale',
            builder:
                _lui_ds_widgetbook_widgetbook_use_cases_foundations_typography
                    .typeScale,
          ),
        ],
      ),
    ],
  ),
];
