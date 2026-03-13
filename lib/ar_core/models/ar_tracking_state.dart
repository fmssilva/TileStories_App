import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';

/// AR session tracking states
///
/// Represents the current state of the AR tracking system.
/// Used to provide feedback to the user and manage UI states.
enum ARTrackingState {
  /// AR session is initializing (starting camera, loading configs)
  initializing,

  /// AR is actively searching for reference images
  searching,

  /// Reference image detected and actively tracked
  tracking,

  /// Tracking was active but is temporarily lost
  /// (e.g., user moved camera away from target)
  limited,

  /// AR session paused (app backgrounded)
  paused,

  /// AR session stopped (user navigated away)
  stopped,

  /// Error occurred during AR session
  error,
}

/// Extension for UI-friendly tracking state descriptions
extension ARTrackingStateExtension on ARTrackingState {
  /// Returns a user-facing translatable description of the tracking state.
  ///
  /// Use with ref.tr() in widgets:
  ///   Text(ref.tr(state.description))
  TranslatableString get description {
    switch (this) {
      case ARTrackingState.initializing:
        return const TranslatableString(
          pt: 'A inicializar AR...',
          en: 'Initializing AR...',
        );
      case ARTrackingState.searching:
        return const TranslatableString(
          pt: 'A procurar imagem...',
          en: 'Searching for image...',
        );
      case ARTrackingState.tracking:
        return const TranslatableString(
          pt: 'Seguimento ativo',
          en: 'Tracking active',
        );
      case ARTrackingState.limited:
        return const TranslatableString(
          pt: 'Seguimento limitado',
          en: 'Limited tracking',
        );
      case ARTrackingState.paused:
        return const TranslatableString(pt: 'Em pausa', en: 'Paused');
      case ARTrackingState.stopped:
        return const TranslatableString(pt: 'Parado', en: 'Stopped');
      case ARTrackingState.error:
        return const TranslatableString(pt: 'Erro no AR', en: 'AR error');
    }
  }

  /// Returns true if AR is actively tracking
  bool get isTracking => this == ARTrackingState.tracking;

  /// Returns true if AR is searching or has limited tracking
  bool get isSearching =>
      this == ARTrackingState.searching || this == ARTrackingState.limited;

  /// Returns true if AR has an error
  bool get hasError => this == ARTrackingState.error;
}
