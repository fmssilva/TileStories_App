import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../design/design_system.dart';
import '../../utils/i18n/extensions/context_extensions.dart';
import '../../utils/i18n/models/translatable_string.dart';

/// Possible states of the camera permission from this gate's perspective.
enum _CameraPermissionState {
  /// Not yet checked.
  unknown,

  /// [Permission.camera] is granted — the child can render.
  granted,

  /// [Permission.camera] is denied — can be requested again.
  denied,

  /// [Permission.camera] is permanently denied — user must open settings.
  permanentlyDenied,
}

/// Guards the live AR scene behind a camera-permission check.
///
/// - **granted** → renders [child] (the live camera scene).
/// - **denied** → shows a "request permission" card with an Allowar button.
/// - **permanentlyDenied** → shows an "open settings" card.
///
/// The check happens once in [initState] and is re-triggered every time the
/// user returns from settings (via an [AppLifecycleListener]).
///
/// Design-token styled; all strings use `ref.tr(t(...))` (PT first).
class CameraPermissionGate extends ConsumerStatefulWidget {
  /// The widget to display when the camera permission has been granted.
  final Widget child;

  const CameraPermissionGate({super.key, required this.child});

  @override
  ConsumerState<CameraPermissionGate> createState() =>
      _CameraPermissionGateState();
}

class _CameraPermissionGateState extends ConsumerState<CameraPermissionGate> {
  _CameraPermissionState _permissionState = _CameraPermissionState.unknown;

  late final AppLifecycleListener _lifecycleListener;

  /// Periodic re-check timer used while permission is still `denied`.
  ///
  /// The camera package may grant permission implicitly when
  /// [CameraController.initialize] is called — the OS dialog is shown by the
  /// camera plugin, not by this gate.  Polling at 1-second intervals lets the
  /// gate update its UI as soon as the underlying permission flips to granted.
  Timer? _retryTimer;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: _checkPermission, // Re-check when user returns from settings
    );
    _checkPermission();
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    _lifecycleListener.dispose();
    super.dispose();
  }

  void _startRetryTimer() {
    _retryTimer?.cancel();
    _retryTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_permissionState == _CameraPermissionState.granted) {
        _retryTimer?.cancel();
        _retryTimer = null;
      } else {
        _checkPermission();
      }
    });
  }

  Future<void> _checkPermission() async {
    // On web, permission_handler doesn't work — the browser handles camera
    // permission natively when the camera API is first accessed.
    // Skip the gate and render the child directly.
    if (kIsWeb) {
      if (mounted) {
        setState(() => _permissionState = _CameraPermissionState.granted);
      }
      return;
    }
    final status = await Permission.camera.status;
    _applyStatus(status);
  }

  Future<void> _requestPermission() async {
    final status = await Permission.camera.request();
    _applyStatus(status);
  }

  void _applyStatus(PermissionStatus status) {
    if (!mounted) return;
    setState(() {
      if (status.isGranted) {
        _permissionState = _CameraPermissionState.granted;
        _retryTimer?.cancel();
        _retryTimer = null;
      } else if (status.isPermanentlyDenied) {
        _permissionState = _CameraPermissionState.permanentlyDenied;
        _retryTimer?.cancel();
        _retryTimer = null;
      } else {
        _permissionState = _CameraPermissionState.denied;
        // The camera package may have granted permission implicitly via
        // CameraController.initialize() without going through this gate.
        // Poll every second so the gate updates as soon as it is granted.
        if (_retryTimer == null) _startRetryTimer();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return switch (_permissionState) {
      _CameraPermissionState.granted => widget.child,
      _CameraPermissionState.denied => _buildDeniedUI(context),
      _CameraPermissionState.permanentlyDenied => _buildPermanentlyDeniedUI(
        context,
      ),
      _CameraPermissionState.unknown => _buildLoadingUI(),
    };
  }

  // ── Permission states UI ──────────────────────────────────────────────────

  Widget _buildLoadingUI() {
    return const ColoredBox(
      color: Colors.black,
      child: Center(child: CircularProgressIndicator(color: Colors.white)),
    );
  }

  Widget _buildDeniedUI(BuildContext context) {
    return _PermissionCard(
      icon: Icons.camera_alt_outlined,
      title: ref.tr(
        t(
          pt: 'Permissão de Câmera Necessária',
          en: 'Camera Permission Required',
        ),
      ),
      body: ref.tr(
        t(
          pt: 'Para usar o modo AR ao Vivo, a aplicação precisa de acesso à câmera do dispositivo.',
          en: 'To use AR Live mode, the app needs access to the device camera.',
        ),
      ),
      buttonLabel: ref.tr(t(pt: 'Permitir Câmera', en: 'Allow Camera')),
      buttonIcon: Icons.check_circle_outline,
      onButtonPressed: _requestPermission,
    );
  }

  Widget _buildPermanentlyDeniedUI(BuildContext context) {
    return _PermissionCard(
      icon: Icons.no_photography_outlined,
      title: ref.tr(t(pt: 'Câmera Bloqueada', en: 'Camera Blocked')),
      body: ref.tr(
        t(
          pt: 'O acesso à câmera foi negado permanentemente. Abra as Definições do dispositivo para o ativar.',
          en: 'Camera access was permanently denied. Open device Settings to enable it.',
        ),
      ),
      buttonLabel: ref.tr(t(pt: 'Abrir Definições', en: 'Open Settings')),
      buttonIcon: Icons.settings_outlined,
      onButtonPressed: openAppSettings,
    );
  }
}

// ── Private helper widget ─────────────────────────────────────────────────────

/// Reusable card used by both the "denied" and "permanently denied" states.
class _PermissionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final String buttonLabel;
  final IconData buttonIcon;
  final VoidCallback onButtonPressed;

  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.buttonLabel,
    required this.buttonIcon,
    required this.onButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Card(
          margin: const EdgeInsets.all(Spacing.xl),
          color: context.surface.withAlpha((255 * 0.9).round()),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(RadiusTokens.lg),
          ),
          child: Padding(
            padding: const EdgeInsets.all(Spacing.xl2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 64, color: context.primary),
                const SizedBox(height: Spacing.lg),
                Text(
                  title,
                  style: context.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: Spacing.md),
                Text(
                  body,
                  style: context.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: Spacing.xl2),
                FilledButton.icon(
                  onPressed: onButtonPressed,
                  icon: Icon(buttonIcon),
                  label: Text(buttonLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
