// =============================================================================
// Task 1.9 — HOME CTA WIDGET TESTS
// =============================================================================
//
// Tests for the Phase 1 CTAs added to [HomePage]:
//   1. "Explorar com AR" FilledButton renders in PT
//   2. "Explorar com AR" renders in English
//   3. "Explorar com AR" renders in Spanish
//   4. "Explorar sem AR" OutlinedButton renders in PT
//   5. "Explorar sem AR" renders in English
//   6. "Explorar sem AR" renders in Spanish
//   7. "Explorar sem AR" navigates to /panorama without touching permission
//   8. Permission granted → navigates to /panorama
//   9. Permission denied → shows dialog with fallback "Explorar sem AR"
//  10. Permission permanently denied → shows dialog with "Abrir definições"
//  11. Permission denied dialog fallback taps navigate to /panorama
//  12. LanguageSwitcher is visible in the header
//  13. ThemeSwitcher is visible in the header
//  14. AR unavailable → cameraPermissionProvider never called
//  15. AR unavailable → router navigates to /panorama
//
// Run with:
//   flutter test lib/domains/home/test/widgets/home_cta_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_availability.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/domains/home/providers/camera_permission_provider.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/providers/ar_infrastructure_providers.dart'
    show arAvailabilityProvider;
import 'package:grande_panorama_ar/utils/i18n/models/language.dart';
import 'package:grande_panorama_ar/utils/i18n/widgets/language_switcher.dart';

import '../helpers/test_helpers.dart';

// =============================================================================
// Mock permission factory helpers
// =============================================================================

// ignore: prefer_expression_function_bodies
dynamic _mockPermission(PermissionStatus status) {
  return cameraPermissionProvider.overrideWith(
    (_) =>
        () async => status,
  );
}

// =============================================================================
// TESTS
// =============================================================================

void main() {
  // ===========================================================================
  // 1–6. CTA label text in PT / EN / ES
  // ===========================================================================

  group('HomeCtaButtons — Portuguese labels', () {
    testWidgets('"Explorar com AR" FilledButton shows PT label', (
      tester,
    ) async {
      await pumpHomePage(tester);
      expect(find.text('Explorar com AR'), findsOneWidget);
    });

    testWidgets('"Explorar sem AR" OutlinedButton shows PT label', (
      tester,
    ) async {
      await pumpHomePage(tester);
      expect(find.text('Explorar sem AR'), findsAtLeast(1));
    });
  });

  group('HomeCtaButtons — English labels', () {
    testWidgets('"Explore with AR" shows in English', (tester) async {
      await pumpHomePage(tester, language: Language.english);
      expect(find.text('Explore with AR'), findsOneWidget);
    });

    testWidgets('"Explore without AR" shows in English', (tester) async {
      await pumpHomePage(tester, language: Language.english);
      expect(find.text('Explore without AR'), findsAtLeast(1));
    });
  });

  group('HomeCtaButtons — Spanish labels', () {
    testWidgets('"Explorar con AR" shows in Spanish', (tester) async {
      await pumpHomePage(tester, language: Language.spanish);
      expect(find.text('Explorar con AR'), findsOneWidget);
    });

    testWidgets('"Explorar sin AR" shows in Spanish', (tester) async {
      await pumpHomePage(tester, language: Language.spanish);
      expect(find.text('Explorar sin AR'), findsAtLeast(1));
    });
  });

  // ===========================================================================
  // 7. "Explorar sem AR" navigates without touching permission
  // ===========================================================================

  group('HomeCtaButtons — Explorar sem AR navigation', () {
    testWidgets(
      '"Explorar sem AR" navigates to /panorama directly (no permission prompt)',
      (tester) async {
        // Permission mock should NOT be called at all — override just in case
        // so any accidental call would return granted (rather than crash).
        var permissionCalled = false;
        final container = await pumpHomePage(
          tester,
          overrides: [
            cameraPermissionProvider.overrideWith(
              (_) => () async {
                permissionCalled = true;
                return PermissionStatus.granted;
              },
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.tap(find.byKey(const Key('cta_explorar_sem_ar')));
        await tester.pumpAndSettle();

        // Must navigate without requesting permission
        expect(permissionCalled, isFalse);
        expect(find.text('__panorama__'), findsOneWidget);
      },
    );
  });

  // ===========================================================================
  // 8. Permission granted → navigates
  // ===========================================================================

  group('HomeCtaButtons — permission granted', () {
    testWidgets('tapping "Explorar com AR" when granted → /panorama', (
      tester,
    ) async {
      await pumpHomePage(
        tester,
        overrides: [_mockPermission(PermissionStatus.granted)],
      );

      await tester.tap(find.byKey(const Key('cta_explorar_com_ar')));
      await tester.pumpAndSettle();

      expect(find.text('__panorama__'), findsOneWidget);
    });
  });

  // ===========================================================================
  // 9. Permission denied → dialog with fallback
  // ===========================================================================

  group('HomeCtaButtons — permission denied dialog', () {
    testWidgets('denied → shows dialog', (tester) async {
      await pumpHomePage(
        tester,
        overrides: [_mockPermission(PermissionStatus.denied)],
      );

      await tester.tap(find.byKey(const Key('cta_explorar_com_ar')));
      await tester.pump(); // trigger async then rebuild
      await tester.pump(const Duration(milliseconds: 100));

      // AlertDialog should be visible
      expect(find.byType(AlertDialog), findsOneWidget);
    });

    testWidgets('denied dialog contains "Explorar sem AR" fallback button', (
      tester,
    ) async {
      await pumpHomePage(
        tester,
        overrides: [_mockPermission(PermissionStatus.denied)],
      );

      await tester.tap(find.byKey(const Key('cta_explorar_com_ar')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.byKey(const Key('permission_denied_fallback')),
        findsOneWidget,
      );
    });

    testWidgets('denied dialog fallback taps navigate to /panorama', (
      tester,
    ) async {
      await pumpHomePage(
        tester,
        overrides: [_mockPermission(PermissionStatus.denied)],
      );

      await tester.tap(find.byKey(const Key('cta_explorar_com_ar')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.byKey(const Key('permission_denied_fallback')));
      await tester.pumpAndSettle();

      expect(find.text('__panorama__'), findsOneWidget);
    });
  });

  // ===========================================================================
  // 10. Permanently denied → dialog with settings button
  // ===========================================================================

  group('HomeCtaButtons — permanently denied dialog', () {
    testWidgets('permanently denied → shows dialog with settings button', (
      tester,
    ) async {
      await pumpHomePage(
        tester,
        overrides: [_mockPermission(PermissionStatus.permanentlyDenied)],
      );

      await tester.tap(find.byKey(const Key('cta_explorar_com_ar')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(AlertDialog), findsOneWidget);
      // "Abrir definições" should be visible (no fallback navigate button)
      expect(find.text('Abrir definições'), findsOneWidget);
      expect(find.byKey(const Key('permission_denied_fallback')), findsNothing);
    });
  });

  // ===========================================================================
  // 12–13. Language + theme switchers visible
  // ===========================================================================

  group('HomeCtaButtons — header switchers', () {
    testWidgets('LanguageSwitcher is visible in the header', (tester) async {
      await pumpHomePage(tester);
      expect(find.byType(LanguageSwitcher), findsOneWidget);
    });

    testWidgets('ThemeSwitcher is visible in the header', (tester) async {
      await pumpHomePage(tester);
      expect(find.byType(ThemeSwitcher), findsOneWidget);
    });
  });

  // ===========================================================================
  // 14–15. AR availability guard (Task 1.9)
  // ===========================================================================

  group('HomeCtaButtons — AR availability guard', () {
    testWidgets('AR unavailable → cameraPermissionProvider never called', (
      tester,
    ) async {
      var permissionCalled = false;
      final container = await pumpHomePage(
        tester,
        overrides: [
          // Device does not support ARCore/ARKit
          arAvailabilityProvider.overrideWith(
            (_) async => ArAvailability.unavailable,
          ),
          cameraPermissionProvider.overrideWith(
            (_) => () async {
              permissionCalled = true;
              return PermissionStatus.granted;
            },
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.tap(find.byKey(const Key('cta_explorar_com_ar')));
      // Allow the async availability check + navigation to complete.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(
        permissionCalled,
        isFalse,
        reason:
            'Camera permission must NOT be requested when AR is unavailable',
      );
    });

    testWidgets('AR unavailable → navigates directly to /panorama', (
      tester,
    ) async {
      final container = await pumpHomePage(
        tester,
        overrides: [
          arAvailabilityProvider.overrideWith(
            (_) async => ArAvailability.unavailable,
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.tap(find.byKey(const Key('cta_explorar_com_ar')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(
        find.text('__panorama__'),
        findsOneWidget,
        reason: 'Tapping AR CTA with unavailable AR must navigate to panorama',
      );
    });
  });
}
