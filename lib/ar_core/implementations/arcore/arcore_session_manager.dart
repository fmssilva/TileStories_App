import 'dart:async';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:flutter/material.dart';

// ── plugin imports (prefixed to avoid collision with our own ARSessionManager) ─
import 'package:ar_flutter_plugin_plus/widgets/ar_view.dart' show ARView;
import 'package:ar_flutter_plugin_plus/datatypes/config_planedetection.dart'
    show PlaneDetectionConfig;
import 'package:ar_flutter_plugin_plus/managers/ar_session_manager.dart'
    as plugin
    show ARSessionManager;
import 'package:ar_flutter_plugin_plus/managers/ar_object_manager.dart'
    show ARObjectManager;
import 'package:ar_flutter_plugin_plus/managers/ar_anchor_manager.dart'
    show ARAnchorManager;
import 'package:ar_flutter_plugin_plus/managers/ar_location_manager.dart'
    show ARLocationManager;

// ── own abstractions ──────────────────────────────────────────────────────────
import '../../abstractions/ar_session_manager.dart';
import '../../models/ar_session_config.dart';
import '../../models/ar_tracking_state.dart';

/// Real ARCore/ARKit session manager powered by ar_flutter_plugin_plus.
///
/// ## Lifecycle
/// 1. Call [buildARWidget] and include the returned widget in the widget tree.
///    The widget renders the live camera feed and hosts the native AR surface.
/// 2. Call [initialize] — waits until the native view is ready (i.e. the widget
///    has been mounted and [_onARViewCreated] has been called back by the plugin).
/// 3. Call [start] to begin image tracking.
/// 4. [pause]/[resume] as needed (usually driven by the [PanoramaARController]).
/// 5. Call [dispose] when done to free native resources.
///
/// ## Thread safety
/// All plugin callbacks arrive on the platform thread which Flutter routes to
/// the UI isolate, so no extra synchronisation is needed.
class ARCoreSessionManager implements ARSessionManager {
  // ── plugin manager references (set in _onARViewCreated) ───────────────────
  plugin.ARSessionManager? _pluginSession;
  ARObjectManager? _pluginObjects;
  // ignore: unused_field
  ARAnchorManager? _pluginAnchors;

  // ── initialisation handshake ──────────────────────────────────────────────
  /// Completed once the ARView widget fires onARViewCreated.
  final Completer<void> _viewReady = Completer<void>();

  // ── session config — stored for diagnostics / future use ─────────────────
  // ignore: unused_field
  ARSessionConfig? _config;

  // ── image paths for tracking (populated by ARCoreImageTracker before start)
  // We store them here so start() can pass them to onInitialize.
  // ARCoreImageTracker calls [addTrackingImagePath] after registerImage.
  final List<String> _trackingImagePaths = [];

  // ── state stream ──────────────────────────────────────────────────────────
  final StreamController<ARTrackingState> _stateController =
      StreamController<ARTrackingState>.broadcast();
  bool _isActive = false;

  // ── widget (created once, reused) ─────────────────────────────────────────
  /// Built lazily the first time [buildARWidget] is called and reused
  /// afterwards.  ARView must be created exactly once per session: recreating
  /// it destroys and re-creates the underlying GL surface, causing a flicker
  /// and a new onARViewCreated callback.
  Widget? _arViewWidget;

  // ── ARSessionManager contract ─────────────────────────────────────────────

  @override
  Widget buildARWidget(BuildContext context) {
    _arViewWidget ??= ARView(
      key: const ValueKey('arcore_session_view'),
      onARViewCreated: _onARViewCreated,
      planeDetectionConfig: PlaneDetectionConfig.none, // image-only tracking
    );
    return _arViewWidget!;
  }

  @override
  Future<void> initialize(ARSessionConfig config) async {
    _config = config;
    _updateState(ARTrackingState.initializing);

    if (kDebugMode) debugPrint('[ARCore] Waiting for ARView to mount…');
    // Blocks until the widget is placed in the tree and the native surface is ready.
    await _viewReady.future;
    if (kDebugMode) debugPrint('[ARCore] ARView ready — session initialised');
  }

  @override
  Future<void> start() async {
    final session = _pluginSession;
    if (session == null) {
      throw ARException(
        'Cannot start: ARCoreSessionManager has not been initialised. '
        'Call initialize() after buildARWidget() is in the tree.',
      );
    }

    final List<String> imagePaths = _trackingImagePaths;

    if (kDebugMode) {
      debugPrint('[ARCore] Starting session with images: $imagePaths');
    }

    await session.onInitialize(
      showAnimatedGuide: false,
      showFeaturePoints: false,
      showPlanes: false,
      showWorldOrigin: false,
      handleTaps: false,
      trackingImagePaths: imagePaths.isEmpty ? null : imagePaths,
      continuousImageTracking: true,
      imageTrackingUpdateIntervalMs: 100,
    );

    _pluginObjects?.onInitialize();
    _isActive = true;
    _updateState(ARTrackingState.searching);
    if (kDebugMode) debugPrint('[ARCore] Session started');
  }

  @override
  Future<void> pause() async {
    // The plugin handles actual pause via Android lifecycle callbacks
    // (onActivityPaused). We just update our state model.
    _isActive = false;
    _updateState(ARTrackingState.paused);
    if (kDebugMode) debugPrint('[ARCore] Session paused');
  }

  @override
  Future<void> resume() async {
    _isActive = true;
    _updateState(ARTrackingState.searching);
    if (kDebugMode) debugPrint('[ARCore] Session resumed');
  }

  @override
  Future<void> dispose() async {
    _updateState(ARTrackingState.stopped);
    _isActive = false;
    await _pluginSession?.dispose();
    await _stateController.close();
    if (kDebugMode) debugPrint('[ARCore] Session disposed');
  }

  @override
  Stream<ARTrackingState> get stateStream => _stateController.stream;

  @override
  bool get isActive => _isActive;

  // ── Plugin callback ───────────────────────────────────────────────────────

  /// Called by ARView once the native surface is ready.
  ///
  /// Wires the plugin managers and registers the tracking-state callback,
  /// then completes [_viewReady] so [initialize] can unblock.
  Future<void> _onARViewCreated(
    plugin.ARSessionManager sessionManager,
    ARObjectManager objectManager,
    ARAnchorManager anchorManager,
    ARLocationManager locationManager,
  ) async {
    _pluginSession = sessionManager;
    _pluginObjects = objectManager;
    _pluginAnchors = anchorManager;

    // Bridge tracking state changes → our stream
    sessionManager.onTrackingStateChanged = (String state, String reason) {
      if (kDebugMode) {
        debugPrint('[ARCore] Tracking state: $state ($reason)');
      }
      _updateState(_mapPluginState(state));
    };

    if (!_viewReady.isCompleted) {
      _viewReady.complete();
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  void _updateState(ARTrackingState newState) {
    _stateController.add(newState);
  }

  ARTrackingState _mapPluginState(String state) {
    switch (state.toLowerCase()) {
      case 'tracking':
        return ARTrackingState.tracking;
      case 'paused':
        return ARTrackingState.paused;
      case 'stopped':
        return ARTrackingState.stopped;
      case 'initializing':
        return ARTrackingState.initializing;
      default:
        // Plugin also emits 'notavailable' and 'limitedwithreasonexcessivemotion' etc.
        return ARTrackingState.searching;
    }
  }

  /// Internal access for ARCoreImageTracker ────────────────────────────────

  /// Returns the underlying plugin session manager.
  ///
  /// [ARCoreImageTracker] uses this to register [onImageDetected].
  /// Null before [initialize] resolves (before ARView is mounted).
  plugin.ARSessionManager? get pluginSessionManager => _pluginSession;

  /// Future that resolves when the ARView surface is ready.
  ///
  /// [ARCoreImageTracker] awaits this before registering callbacks.
  Future<void> get viewReady => _viewReady.future;

  /// Register an image asset path to track.
  ///
  /// Called by [ARCoreImageTracker.registerImage] so that [start] passes the
  /// correct set of image paths to the plugin's [onInitialize].
  void addTrackingImagePath(String assetPath) {
    if (!_trackingImagePaths.contains(assetPath)) {
      _trackingImagePaths.add(assetPath);
    }
  }
}
