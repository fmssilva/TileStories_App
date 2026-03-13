import 'package:flutter/material.dart';
import '../models/ar_session_config.dart';
import '../models/ar_tracking_state.dart';

/// Abstract AR session manager
///
/// Manages the lifecycle of an AR session.
/// Implementations handle platform-specific AR functionality
/// (ARCore for Android, ARKit for iOS, Unity AR Foundation, etc.).
abstract class ARSessionManager {
  /// Initialize AR session with configuration
  ///
  /// Must be called before [start].
  /// Throws [ARException] if initialization fails.
  Future<void> initialize(ARSessionConfig config);

  /// Start the AR session
  ///
  /// Begins camera feed and AR processing.
  /// Throws [ARException] if session not initialized.
  Future<void> start();

  /// Pause the AR session
  ///
  /// Called when app goes to background.
  /// Preserves session state for later resume.
  Future<void> pause();

  /// Resume a paused AR session
  ///
  /// Called when app returns to foreground.
  Future<void> resume();

  /// Stop and clean up the AR session
  ///
  /// Releases all resources. Session must be reinitialized to use again.
  Future<void> dispose();

  /// Stream of session state changes
  ///
  /// Emits whenever the AR tracking state changes
  /// (initializing, searching, tracking, etc.).
  Stream<ARTrackingState> get stateStream;

  /// Check if session is currently active
  bool get isActive;

  /// Returns the platform AR view widget that must be placed in the widget tree.
  ///
  /// For real AR engines (ARCore, ARKit): returns the native AR camera view widget
  /// that renders the live camera feed and manages the GL rendering surface.
  /// For mock implementations: returns [SizedBox.shrink] (invisible placeholder).
  ///
  /// **Important:** the widget must be rendered before [initialize] resolves —
  /// ARCore/ARKit need the surface alive to set up the session.
  Widget buildARWidget(BuildContext context) => const SizedBox.shrink();
}

/// Exception thrown by AR operations
class ARException implements Exception {
  final String message;
  final Object? cause;

  ARException(this.message, [this.cause]);

  @override
  String toString() =>
      'ARException: $message${cause != null ? ' (cause: $cause)' : ''}';
}
