// =============================================================================
// CameraPermissionGate — WIDGET TESTS
// =============================================================================
//
// Tests for [CameraPermissionGate] covering:
//   • Loading state: CircularProgressIndicator shown while status is unknown
//   • Denied state: "request permission" card shown; button triggers request
//   • Permanently denied state: "open settings" card shown
//   • Granted state: child widget rendered
//
// We mock the "flutter.baseflow.com/permissions/methods" method channel so
// permission status can be controlled in tests without real device hardware.
//
// i18n strings tested in PT (default locale) and EN.
//
// Run with:
//   flutter test lib/ar_core/test/camera_permission_gate_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/ar_core/widgets/camera_permission_gate.dart';
import 'package:grande_panorama_ar/utils/i18n/providers/language_provider.dart';
import 'package:grande_panorama_ar/utils/i18n/models/language.dart';

import '../../domains/panorama/test/helpers/test_helpers.dart'
    show FixedPortugueseLanguageNotifier;

// ─── Permission method-channel mock ──────────────────────────────────────────

const _kPermissionChannel = MethodChannel(
  'flutter.baseflow.com/permissions/methods',
);

/// Status codes from the permission_handler package (PermissionStatus enum).
///
/// Declared here to avoid depending on the package internals in tests.
/// Enum order: denied=0, granted=1, restricted=2, limited=3, permanentlyDenied=4
const _kGranted = 1;
const _kDenied = 0;
const _kPermanentlyDenied = 4;

/// Installs a handler that returns [statusCode] for every `checkPermissionStatus`
/// and `requestPermissions` call.
void _mockPermission(int statusCode) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_kPermissionChannel, (call) async {
        switch (call.method) {
          case 'checkPermissionStatus':
            return statusCode;
          case 'requestPermissions':
            // Returns a map: {permissionValue: statusCode}
            final permissions = call.arguments as List<dynamic>?;
            if (permissions == null) return <int, int>{};
            return {for (final p in permissions) p as int: statusCode};
          case 'openAppSettings':
            return true;
          case 'checkServiceStatus':
            return 1; // enabled
          default:
            return null;
        }
      });
}

void _removeMock() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_kPermissionChannel, null);
}

// ─── Test app wrapper ─────────────────────────────────────────────────────────

/// Wraps the gate in a minimal Material app.
///
/// [languageProvider] is overridden with [FixedPortugueseLanguageNotifier] (or
/// [FixedEnglishLanguageNotifier] when [locale] is EN) so tests never touch
/// SharedPreferences — avoiding "SharedPreferencesAsyncPlatform not set".
Widget _app(Widget gate, {Locale locale = const Locale('pt')}) {
  return ProviderScope(
    overrides: [
      languageProvider.overrideWith(
        locale.languageCode == 'en'
            ? _FixedEnglishLanguageNotifier.new
            : FixedPortugueseLanguageNotifier.new,
      ),
    ],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      home: Scaffold(body: gate),
    ),
  );
}

// ─── Language fixtures ────────────────────────────────────────────────────────

/// English language override — avoids SharedPreferences in tests.
class _FixedEnglishLanguageNotifier extends LanguageNotifier {
  @override
  Language build() => Language.english;
}

// ─── Tests ────────────────────────────────────────────────────────────────────

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(_removeMock);

  group('CameraPermissionGate — granted', () {
    testWidgets('renders child when camera permission is granted', (
      tester,
    ) async {
      _mockPermission(_kGranted);

      await tester.pumpWidget(
        _app(
          const CameraPermissionGate(
            child: SizedBox(key: Key('child'), width: 100, height: 100),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('child')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });

  group('CameraPermissionGate — denied', () {
    testWidgets('shows PT title when permission is denied', (tester) async {
      _mockPermission(_kDenied);

      await tester.pumpWidget(
        _app(
          const CameraPermissionGate(child: SizedBox()),
          locale: const Locale('pt'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Permissão de Câmera Necessária'), findsOneWidget);
    });

    testWidgets('shows EN title when permission is denied (EN locale)', (
      tester,
    ) async {
      _mockPermission(_kDenied);

      await tester.pumpWidget(
        _app(
          const CameraPermissionGate(child: SizedBox()),
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Camera Permission Required'), findsOneWidget);
    });

    testWidgets('shows "Permitir Câmera" button (PT) when denied', (
      tester,
    ) async {
      _mockPermission(_kDenied);

      await tester.pumpWidget(
        _app(
          const CameraPermissionGate(child: SizedBox()),
          locale: const Locale('pt'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Permitir Câmera'), findsOneWidget);
    });

    testWidgets('tapping allow button triggers permission request', (
      tester,
    ) async {
      int requestCallCount = 0;

      // Custom handler: track requestPermissions calls.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_kPermissionChannel, (call) async {
            if (call.method == 'checkPermissionStatus') return _kDenied;
            if (call.method == 'requestPermissions') {
              requestCallCount++;
              // Grant after the first request.
              final permissions = call.arguments as List<dynamic>? ?? [];
              return {for (final p in permissions) p as int: _kGranted};
            }
            return null;
          });

      await tester.pumpWidget(
        _app(
          const CameraPermissionGate(
            child: SizedBox(key: Key('child'), width: 100, height: 100),
          ),
          locale: const Locale('pt'),
        ),
      );
      await tester.pumpAndSettle();

      // Tap the "Permitir Câmera" button.
      await tester.tap(find.text('Permitir Câmera'));
      await tester.pumpAndSettle();

      // Permission was requested.
      expect(requestCallCount, greaterThanOrEqualTo(1));

      // Child is now visible (permission granted after request).
      expect(find.byKey(const Key('child')), findsOneWidget);
    });

    testWidgets('child is NOT shown when denied', (tester) async {
      _mockPermission(_kDenied);

      await tester.pumpWidget(
        _app(
          const CameraPermissionGate(
            child: SizedBox(key: Key('child'), width: 100, height: 100),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('child')), findsNothing);
    });
  });

  group('CameraPermissionGate — permanently denied', () {
    testWidgets('shows "Câmera Bloqueada" title in PT', (tester) async {
      _mockPermission(_kPermanentlyDenied);

      await tester.pumpWidget(
        _app(
          const CameraPermissionGate(child: SizedBox()),
          locale: const Locale('pt'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Câmera Bloqueada'), findsOneWidget);
    });

    testWidgets('shows "Camera Blocked" title in EN', (tester) async {
      _mockPermission(_kPermanentlyDenied);

      await tester.pumpWidget(
        _app(
          const CameraPermissionGate(child: SizedBox()),
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Camera Blocked'), findsOneWidget);
    });

    testWidgets('shows "Abrir Definições" button in PT', (tester) async {
      _mockPermission(_kPermanentlyDenied);

      await tester.pumpWidget(
        _app(
          const CameraPermissionGate(child: SizedBox()),
          locale: const Locale('pt'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Abrir Definições'), findsOneWidget);
    });

    testWidgets('child is NOT shown when permanently denied', (tester) async {
      _mockPermission(_kPermanentlyDenied);

      await tester.pumpWidget(
        _app(
          const CameraPermissionGate(
            child: SizedBox(key: Key('child'), width: 100, height: 100),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('child')), findsNothing);
    });
  });

  group('CameraPermissionGate — loading state', () {
    testWidgets('shows spinner before permission check resolves', (
      tester,
    ) async {
      // Use a completer to hold the permission response so we can see the
      // loading state before it resolves.
      final Completer<int> completer = Completer<int>();

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_kPermissionChannel, (call) async {
            if (call.method == 'checkPermissionStatus') {
              return completer.future;
            }
            return null;
          });

      await tester.pumpWidget(
        _app(const CameraPermissionGate(child: SizedBox())),
      );
      // One pump — async check not complete yet → loading shown.
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Resolve to avoid pending async after test ends.
      completer.complete(_kGranted);
      await tester.pumpAndSettle();
    });
  });
}
