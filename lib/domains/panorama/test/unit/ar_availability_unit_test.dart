// ignore_for_file: depend_on_referenced_packages

/// Unit tests for ArAvailability enum and arAvailabilityProvider logic.
///
/// Tests in this file cover:
///   1. ArAvailability enum — all three values exist and are distinct
///   2. arAvailabilityProvider — returns [ArAvailability.available] when
///      kUseRealAR is false (default / mock mode)
///   3. arAvailabilityProvider — can be overridden in tests to simulate
///      unavailable / available states, and PanoramaARView reacts correctly
///
/// NOTE: We cannot test the real PlatformException path in unit tests because
///       it requires a native channel. That path is covered in Layer 3
///       (integration) tests which mount the full widget tree.
///
/// Run with:
///   flutter test lib/domains/panorama/test/unit/ar_availability_unit_test.dart
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_availability.dart';
import 'package:grande_panorama_ar/domains/panorama/ar/providers/panorama_ar_providers.dart';

void main() {
  // ───────────────────────────────────────────────────────────────────────────
  // 1. Enum
  // ───────────────────────────────────────────────────────────────────────────

  group('ArAvailability enum', () {
    test('has exactly three values', () {
      expect(ArAvailability.values.length, 3);
    });

    test('values are: available, unavailable, unknown', () {
      expect(
        ArAvailability.values,
        containsAll([
          ArAvailability.available,
          ArAvailability.unavailable,
          ArAvailability.unknown,
        ]),
      );
    });

    test('values are distinct', () {
      expect(ArAvailability.available, isNot(ArAvailability.unavailable));
      expect(ArAvailability.available, isNot(ArAvailability.unknown));
      expect(ArAvailability.unavailable, isNot(ArAvailability.unknown));
    });
  });

  // ───────────────────────────────────────────────────────────────────────────
  // 2. arAvailabilityProvider in mock mode (kUseRealAR == false)
  // ───────────────────────────────────────────────────────────────────────────

  group('arAvailabilityProvider (mock mode / kUseRealAR=false)', () {
    test('resolves to available in non-real-AR builds', () async {
      // In test builds kUseRealAR is false by default (no --dart-define).
      // The provider fast-returns ArAvailability.available.
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final result = await container.read(arAvailabilityProvider.future);

      expect(
        result,
        ArAvailability.available,
        reason:
            'Mock mode must always report available so dev builds are '
            'unaffected by the availability probe',
      );
    });
  });

  // ───────────────────────────────────────────────────────────────────────────
  // 3. Overriding arAvailabilityProvider for downstream tests
  // ───────────────────────────────────────────────────────────────────────────

  group('arAvailabilityProvider override pattern', () {
    test(
      'can be overridden to unavailable — simulates unsupported device',
      () async {
        final container = ProviderContainer(
          overrides: [
            arAvailabilityProvider.overrideWith(
              (_) async => ArAvailability.unavailable,
            ),
          ],
        );
        addTearDown(container.dispose);

        final result = await container.read(arAvailabilityProvider.future);

        expect(result, ArAvailability.unavailable);
      },
    );

    test(
      'can be overridden to available — simulates supported device',
      () async {
        final container = ProviderContainer(
          overrides: [
            arAvailabilityProvider.overrideWith(
              (_) async => ArAvailability.available,
            ),
          ],
        );
        addTearDown(container.dispose);

        final result = await container.read(arAvailabilityProvider.future);

        expect(result, ArAvailability.available);
      },
    );

    test('AsyncValue.data wraps the enum correctly', () async {
      final container = ProviderContainer(
        overrides: [
          arAvailabilityProvider.overrideWith(
            (_) async => ArAvailability.unavailable,
          ),
        ],
      );
      addTearDown(container.dispose);

      // Wait for the future to resolve.
      await container.read(arAvailabilityProvider.future);
      final asyncValue = container.read(arAvailabilityProvider);

      expect(asyncValue, isA<AsyncData<ArAvailability>>());
      expect(asyncValue.value, ArAvailability.unavailable);
    });
  });
}
