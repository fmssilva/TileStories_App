import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

/// Abstraction over [Permission.camera.request()] so tests can override
/// the result without hitting platform channels.
///
/// PRODUCTION: delegates directly to `Permission.camera.request()`.
/// TESTS: override with `cameraPermissionProvider.overrideWith(...)` to
///        return any [PermissionStatus] without a real platform call.
final cameraPermissionProvider = Provider<Future<PermissionStatus> Function()>(
  (_) =>
      () => Permission.camera.request(),
);
