import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'viewport_state.freezed.dart';

/// Describes what part of the panorama is currently visible and how.
///
/// This is the bridge between the frame layer (InteractiveViewer or ARCore camera)
/// and the experience layer (POI markers, timeline slider). The frame layer writes
/// to [ViewportStateNotifier]; the experience layer reads from this state.
///
/// Freezed is justified here: multiple fields + copyWith called in notifier.
@freezed
sealed class ViewportState with _$ViewportState {
  const factory ViewportState({
    /// 1.0 = full panel visible; >1.0 = zoomed in.
    required double zoomLevel,

    /// Normalised (0,0)–(1,1) center of the currently visible region.
    required Offset centerNormalized,

    /// Normalised rect of the currently visible region.
    required Rect visibleRegionNormalized,

    /// Whether the panorama is being shown via InteractiveViewer or live AR camera.
    required ViewportMode mode,
  }) = _ViewportState;

  // Required by the Freezed-generated _ViewportState subclass (calls super._()).
  const ViewportState._();

  /// Initial state: full panel visible, offline mode.
  factory ViewportState.initial() => const ViewportState(
    zoomLevel: 1.0,
    centerNormalized: Offset(0.5, 0.5),
    visibleRegionNormalized: Rect.fromLTWH(0, 0, 1, 1),
    mode: ViewportMode.offline,
  );
}

/// Convenience getters on [ViewportState] that depend on field values.
/// Using an extension instead of class body methods — Freezed 3 pattern for
/// classes that should not define abstract members in the sealed class body.
extension ViewportStateX on ViewportState {
  /// Level-of-detail tier for the current zoom level.
  ///
  /// Drives marker rendering behaviour:
  ///   - [LODTier.overview]  — full panel, all markers as simple dots
  ///   - [LODTier.mid]       — enriched markers (Phase 2)
  ///   - [LODTier.close]     — 3D models low-detail (Phase 3)
  ///   - [LODTier.intimate]  — 3D models high-detail (Phase 3)
  ///
  /// Using if/else because switch on double with comparison patterns is not
  /// idiomatic Dart and requires relational pattern guards.
  LODTier get lodTier {
    if (zoomLevel < 2.0) return LODTier.overview;
    if (zoomLevel < 4.0) return LODTier.mid;
    if (zoomLevel < 8.0) return LODTier.close;
    return LODTier.intimate;
  }
}

/// Whether the panorama is shown via the static offline viewer or the live AR camera.
enum ViewportMode { offline, liveAR }

/// Level-of-detail tier. Used by [POIVisibilityService] to decide marker rendering.
enum LODTier {
  /// Full panel visible — all markers as simple dots.
  overview,

  /// Zoomed in — enriched markers with category badges and names (Phase 2).
  mid,

  /// Zoom 4×–8× — low-detail 3D GLB models (Phase 3).
  close,

  /// Zoom > 8× — high-detail 3D GLB models, 1–3 POIs at a time (Phase 3).
  intimate,
}
