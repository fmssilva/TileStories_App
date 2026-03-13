import 'dart:async';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:flutter/material.dart';
import '../../abstractions/ar_session_manager.dart';
import '../../models/ar_session_config.dart';
import '../../models/ar_tracking_state.dart';

/// Mock AR session manager for testing without real AR
///
/// Simulates AR session lifecycle and state transitions.
/// Useful for:
/// - Testing AR logic without a physical device
/// - UI development without AR hardware
/// - Automated testing
class MockARSessionManager implements ARSessionManager {
  final StreamController<ARTrackingState> _stateController =
      StreamController<ARTrackingState>.broadcast();

  ARTrackingState _currentState = ARTrackingState.stopped;
  bool _isActive = false;

  @override
  Future<void> initialize(ARSessionConfig config) async {
    if (kDebugMode) debugPrint('[MockAR] Initializing AR session...');
    _updateState(ARTrackingState.initializing);

    // Simulate initialization delay (0ms so tests don't leave pending timers)
    await Future<void>.delayed(Duration.zero);

    if (kDebugMode) debugPrint('[MockAR] AR session initialized');
  }

  @override
  Future<void> start() async {
    if (kDebugMode) debugPrint('[MockAR] Starting AR session...');
    _isActive = true;
    _updateState(ARTrackingState.searching);

    if (kDebugMode) debugPrint('[MockAR] AR session started');
  }

  @override
  Future<void> pause() async {
    if (kDebugMode) debugPrint('[MockAR] Pausing AR session...');
    _updateState(ARTrackingState.paused);
    _isActive = false;
  }

  @override
  Future<void> resume() async {
    if (kDebugMode) debugPrint('[MockAR] Resuming AR session...');
    _isActive = true;
    _updateState(ARTrackingState.searching);
  }

  @override
  Future<void> dispose() async {
    if (kDebugMode) debugPrint('[MockAR] Disposing AR session...');
    _updateState(ARTrackingState.stopped);
    _isActive = false;
    await _stateController.close();
  }

  @override
  Stream<ARTrackingState> get stateStream => _stateController.stream;

  @override
  bool get isActive => _isActive;

  @override
  Widget buildARWidget(BuildContext context) => const SizedBox.shrink();

  /// Manually trigger a state change (for testing)
  void simulateStateChange(ARTrackingState newState) {
    _updateState(newState);
  }

  void _updateState(ARTrackingState newState) {
    _currentState = newState;
    _stateController.add(newState);
  }

  ARTrackingState get currentState => _currentState;
}
