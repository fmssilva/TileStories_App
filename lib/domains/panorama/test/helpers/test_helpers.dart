// =============================================================================
// TEST HELPERS — Shared utilities for widget tests in the panorama domain
// =============================================================================
//
// Provides:
//   • [buildTestWidget] — pumps a widget with ProviderScope + MaterialApp using
//     AppTheme.light() and a fixed Portuguese language
//   • [testPOI] / [testPOISurvived] / [testPOIDestroyed] — ready-to-use fixtures
//
// Import this file from any widget test that needs to mount domain widgets.
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/domains/panorama/models/poi.dart';
import 'package:grande_panorama_ar/main.dart' show rootScaffoldMessengerKey;
import 'package:grande_panorama_ar/utils/i18n/models/language.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';
import 'package:grande_panorama_ar/utils/i18n/providers/language_provider.dart';

// =============================================================================
// FIXTURES
// =============================================================================

/// A POI that was intact after the 1755 earthquake (power category)
const testPOISurvived = POI(
  id: '1',
  name: TranslatableString(
    pt: 'Castelo de São Jorge',
    en: "St. George's Castle",
  ),
  category: 'power',
  x: 0.72,
  y: 0.35,
  description: TranslatableString(
    pt: 'Antiga fortaleza moura.',
    en: 'Ancient Moorish fortress.',
  ),
  survivalStatus: 'intact',
);

/// A POI that was destroyed in the 1755 earthquake (religious category)
const testPOIDestroyed = POI(
  id: '2',
  name: TranslatableString(pt: 'Igreja Destruída', en: 'Destroyed Church'),
  category: 'religious',
  x: 0.3,
  y: 0.5,
  description: TranslatableString(
    pt: 'Igreja destruída pelo terramoto.',
    en: 'Church destroyed by the earthquake.',
  ),
  survivalStatus: 'destroyed',
);

/// Default test POI — survived, power category
const testPOI = testPOISurvived;

// =============================================================================
// WIDGET PUMP HELPER
// =============================================================================

/// Pumps [widget] wrapped in [ProviderScope] + [MaterialApp] using the real
/// [AppTheme.light()] and with the language provider seeded to Portuguese.
///
/// The [overrides] parameter allows individual tests to override providers.
///
/// Set [withScaffold] to true to wrap the widget in a [Scaffold] + [ScaffoldMessenger],
/// which is required for tests that expect SnackBars.
Future<void> buildTestWidget(
  WidgetTester tester,
  Widget widget, {
  // ignore: avoid_annotating_with_dynamic
  List<dynamic> overrides = const [],
  bool withScaffold = false,
}) async {
  final languageOverride = languageProvider.overrideWith(
    FixedPortugueseLanguageNotifier.new,
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [languageOverride, ...overrides].cast(),
      child: MaterialApp(
        // Wire the root ScaffoldMessenger key so SnackBars sent via
        // rootScaffoldMessengerKey.currentState?.showSnackBar(...) are
        // findable inside tests.
        scaffoldMessengerKey: rootScaffoldMessengerKey,
        theme: AppTheme.light(),
        home: withScaffold ? Scaffold(body: widget) : widget,
      ),
    ),
  );
}

// =============================================================================
// HELPERS
// =============================================================================

/// A [LanguageNotifier] override that always returns Portuguese without
/// touching SharedPreferences.
class FixedPortugueseLanguageNotifier extends LanguageNotifier {
  @override
  Language build() => Language.portuguese;
}
