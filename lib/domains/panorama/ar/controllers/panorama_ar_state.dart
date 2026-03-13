import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_anchor.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_tracking_state.dart';
import '../../models/poi.dart';
import '../../services/poi_visibility_service.dart';

part 'panorama_ar_state.freezed.dart';

/// State for panorama AR view
///
/// Manages all AR-related state for the panorama domain.
@freezed
sealed class PanoramaARState with _$PanoramaARState {
  const factory PanoramaARState({
    /// Current AR tracking state
    @Default(ARTrackingState.initializing) ARTrackingState trackingState,

    /// All POIs loaded from repository
    @Default([]) List<POI> allPOIs,

    /// Current anchor tracking the panorama image
    ARAnchor? currentAnchor,

    /// Error message if any
    String? errorMessage,

    /// Whether POI markers are visible
    @Default(true) bool showMarkers,

    /// Whether AR Live camera mode is active.
    ///
    /// `false` = offline static-image mode (default).
    /// `true`  = live camera mode (Phase C).
    @Default(false) bool isLiveMode,

    /// Pre-computed render specs from [POIVisibilityService.computeVisible].
    ///
    /// Populated by [PanoramaARController] whenever POIs, viewport state, or
    /// the selected epoch changes.  Empty until POIs are loaded.
    ///
    /// The widget layer reads this list and renders accordingly — it contains
    /// no filtering or visibility logic of its own.
    @Default([]) List<POIRenderSpec> renderSpecs,
  }) = _PanoramaARState;
}
