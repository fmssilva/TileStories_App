import 'dart:math' as math;

import 'package:flutter/material.dart' show Offset;
import 'package:grande_panorama_ar/ar_core/viewport/viewport_state.dart';
import 'package:grande_panorama_ar/domains/panorama/models/poi.dart';
import 'package:grande_panorama_ar/domains/timeline/models/time_period.dart';

/// Minimum screen-distance threshold below which two POI labels will overlap.
///
/// When the screen distance between two markers is below this value (in
/// density-independent pixels), the lower-priority marker's label is hidden
/// to prevent visual clutter. The marker dot remains fully interactive.
///
/// Value of 40 dp is ~one finger width and matches the minimum tap target.
const double kPOILabelHideThresholdDp = 40.0;

// ── POIRenderMode ────────────────────────────────────────────────────────────

/// How a POI should be rendered by the overlay.
///
/// Values are ordered from cheapest to most expensive. The [POIVisibilityService]
/// assigns the appropriate mode based on the current [LODTier] and [POIVisibilityConfig].
///
/// Phase 1 only uses [hidden] and [simpleMarker].
enum POIRenderMode {
  /// Do not render this POI at all (filtered out by epoch or config).
  hidden,

  /// Phase 1: a coloured dot + text label. Tappable.
  simpleMarker,

  /// Phase 2: dot + category badge + distance hint. Tappable.
  enrichedMarker,

  /// Phase 3: low-detail GLB model at panel coordinates.
  model3DLow,

  /// Phase 3: high-detail GLB model, 1–3 POIs at a time.
  model3DHigh,
}

// ── MarkerScaleTier ───────────────────────────────────────────────────────────

/// Visual scale tier for a POI marker, derived from priority rank.
///
/// The [POIVisibilityService] assigns tiers after sorting all visible POIs by
/// priority.  The widget layer maps each tier to a concrete pixel diameter and
/// decides whether to show the type icon and label.
///
/// Tier assignment (Phase 1, max 30 POIs):
///   - [large]  — top 5 by priority  → 48 dp, icon + label
///   - [medium] — rank 6–15          → 36 dp, icon + label
///   - [small]  — rank 16–35         → 24 dp, no icon, label hidden
///   - [micro]  — rank 36+           → 16 dp, no icon, no label
enum MarkerScaleTier {
  /// 48 dp marker: full icon, label always shown.
  large,

  /// 36 dp marker: full icon, label shown when not overlapping.
  medium,

  /// 24 dp marker: no icon, label hidden.
  small,

  /// 16 dp marker: minimal dot, no icon, no label.
  micro;

  /// Pixel diameter in density-independent pixels for this tier.
  double get sizeDp => switch (this) {
    MarkerScaleTier.large => 48.0,
    MarkerScaleTier.medium => 36.0,
    MarkerScaleTier.small => 24.0,
    MarkerScaleTier.micro => 16.0,
  };

  /// Whether the type icon should be drawn inside the marker.
  bool get showIcon => this == large || this == medium;

  /// Whether the label is eligible to show (may still be hidden by overlap rule).
  bool get labelEligible => this == large || this == medium;
}

// ── POIRenderSpec ─────────────────────────────────────────────────────────────

/// Describes how one POI should be rendered at the current moment.
///
/// Produced by [POIVisibilityService.computeVisible].  The widget layer
/// reads [renderSpecs] from [PanoramaARState] — it contains no filtering logic.
class POIRenderSpec {
  const POIRenderSpec({
    required this.poi,
    required this.mode,
    required this.opacity,
    required this.lodScale,
    this.showLabel = true,
  });

  /// The POI to render.
  final POI poi;

  /// How to render it (Phase 1: [POIRenderMode.simpleMarker]).
  final POIRenderMode mode;

  /// Opacity modifier for the entire marker.
  ///
  /// - `1.0` — normal rendering
  /// - `0.70` — damaged POI during earthquake epoch (still standing, but visibly hurt)
  /// - `0.45` — destroyed POI during earthquake epoch (ghostly presence)
  final double opacity;

  /// Visual scale tier for the marker (size + icon/label eligibility).
  final MarkerScaleTier lodScale;

  /// Whether to draw the text label beside the dot.
  ///
  /// Set to `false` by the label-overlap rule when two markers are within
  /// [kPOILabelHideThresholdDp] of each other, or when [lodScale] is
  /// [MarkerScaleTier.small] / [MarkerScaleTier.micro].
  /// The dot remains tappable.
  final bool showLabel;

  @override
  String toString() =>
      'POIRenderSpec(poi.id=${poi.id}, mode=$mode, opacity=$opacity, '
      'lodScale=$lodScale, showLabel=$showLabel)';
}

// ── POIVisibilityConfig ───────────────────────────────────────────────────────

/// Configures the maximum number of markers / models per LOD tier.
///
/// Phase 1 uses [POIVisibilityConfig.phase1] as a compile-time constant.
/// Phase 2 promotes this to a provider so the UI can expose a settings slider.
class POIVisibilityConfig {
  const POIVisibilityConfig({
    required this.maxMarkersOverview,
    required this.maxMarkersMid,
    required this.maxModels3DClose,
    required this.maxModels3DIntimate,
  });

  /// Phase 1 config: show all 30 POIs as simple markers, no 3D models.
  ///
  /// Clustering is deferred to Phase 2 — with only 30 POIs and a wide
  /// panorama the overlap rule is sufficient to prevent unreadable labels.
  const POIVisibilityConfig.phase1()
    : maxMarkersOverview = 30,
      maxMarkersMid = 30,
      maxModels3DClose = 0,
      maxModels3DIntimate = 0;

  /// Max visible markers at [LODTier.overview] zoom level.
  final int maxMarkersOverview;

  /// Max visible markers at [LODTier.mid] zoom level.
  final int maxMarkersMid;

  /// Max visible 3D models at [LODTier.close] zoom level (Phase 3).
  final int maxModels3DClose;

  /// Max visible 3D models at [LODTier.intimate] zoom level (Phase 3).
  final int maxModels3DIntimate;
}

// ── POIVisibilityService ──────────────────────────────────────────────────────

/// Pure business-logic service that decides what to render and how.
///
/// **No state, no Flutter, no AR, no providers.** Takes snapshots of all
/// inputs and returns an ordered list of [POIRenderSpec]. Stateless so it can
/// be unit-tested trivially and reused from any layer.
///
/// ## Rendering pipeline
///
/// 1. **Epoch filter** — remove or dim POIs that don't exist in this time period
/// 2. **Label-overlap rule** — hide labels of lower-priority markers that are
///    within [kPOILabelHideThresholdDp] of a higher-priority one
/// 3. **Sort** — sorted by category priority (ascending), then by POI id
///
/// ## Phase 1 constraints
///
/// - [POIVisibilityConfig.maxModels3DClose] and [maxModels3DIntimate] are `0`
///   → no 3D modes assigned
/// - All visible POIs get [POIRenderMode.simpleMarker]
///
/// ## Phase 2 / 3 extension points
///
/// - Add [POIRenderMode.enrichedMarker] to the LOD tier dispatch in step 2
/// - Add [POIRenderMode.model3DLow] / [model3DHigh] for close/intimate tiers
class POIVisibilityService {
  const POIVisibilityService();

  /// Compute the list of [POIRenderSpec]s for the current state snapshot.
  ///
  /// [allPois] — all POIs in the dataset (unfiltered).
  /// [viewport] — current zoom, visible region, and rendering mode.
  /// [epoch] — selected historical time period.
  /// [config] — max-count limits per LOD tier.
  ///
  /// Returns an empty list if [allPois] is empty.
  /// Returned list is sorted by category priority then by POI id.
  List<POIRenderSpec> computeVisible({
    required List<POI> allPois,
    required ViewportState viewport,
    required TimePeriod epoch,
    required POIVisibilityConfig config,
  }) {
    if (allPois.isEmpty) return const [];

    // ── Step 1: epoch filter + opacity ────────────────────────────────────
    final List<POIRenderSpec> specs = [];

    for (final poi in allPois) {
      final (mode, opacity) = _epochFilter(poi, epoch);
      if (mode == POIRenderMode.hidden) continue;
      specs.add(
        POIRenderSpec(
          poi: poi,
          mode: mode,
          opacity: opacity,
          lodScale: MarkerScaleTier.large,
        ),
      );
    }

    // ── Step 2: cap to LOD-tier limit ─────────────────────────────────────
    // Sort by priority (stable) before capping so the highest-priority POIs
    // survive truncation.
    specs.sort(_compareByPriority);
    final int maxMarkers = switch (viewport.lodTier) {
      LODTier.overview => config.maxMarkersOverview,
      LODTier.mid => config.maxMarkersMid,
      LODTier.close =>
        config.maxModels3DClose > 0
            ? config.maxModels3DClose
            : config.maxMarkersMid,
      LODTier.intimate =>
        config.maxModels3DIntimate > 0
            ? config.maxModels3DIntimate
            : config.maxMarkersMid,
    };

    final List<POIRenderSpec> capped = maxMarkers >= specs.length
        ? specs
        : specs.sublist(0, maxMarkers);

    // ── Step 3: label-overlap suppression ─────────────────────────────────
    // Compute approximate panel screen dimensions in dp for distance math.
    // The image is 2393×817 px at scale 1.0.  At zoom `s`, it occupies
    //   `imageNaturalPx * s` device-independent pixels on screen.
    // We don't have devicePixelRatio here — use a logical-pixel convention:
    //   panelScreenWidthDp  = imageNaturalWidth  * zoomLevel
    //   panelScreenHeightDp = imageNaturalHeight * zoomLevel
    //
    // This is slightly larger than actual dp on hi-DPI devices but is
    // conservative (more overlap detected → fewer hidden labels) and
    // consistent across test environments.
    const double imageNaturalWidth = 2393.0;
    const double imageNaturalHeight = 817.0;
    final double panelW = imageNaturalWidth * viewport.zoomLevel;
    final double panelH = imageNaturalHeight * viewport.zoomLevel;

    // ── Step 4: assign MarkerScaleTier based on priority rank ─────────────
    // Top 5  → large, next 10 → medium, next 20 → small, rest → micro.
    final List<POIRenderSpec> tiered = List.generate(capped.length, (i) {
      final spec = capped[i];
      final tier = switch (i) {
        < 5 => MarkerScaleTier.large,
        < 15 => MarkerScaleTier.medium,
        < 35 => MarkerScaleTier.small,
        _ => MarkerScaleTier.micro,
      };
      // Suppress label for small/micro tiers regardless of overlap.
      final eligibleLabel = tier.labelEligible;
      return POIRenderSpec(
        poi: spec.poi,
        mode: spec.mode,
        opacity: spec.opacity,
        lodScale: tier,
        showLabel: eligibleLabel,
      );
    });

    return _applyLabelOverlapRule(tiered, panelW, panelH);
  }

  // ── Private helpers ──────────────────────────────────────────────────────

  /// Returns `(POIRenderMode, opacity)` for a POI in the given epoch.
  (POIRenderMode, double) _epochFilter(POI poi, TimePeriod epoch) {
    final status = poi.survivalStatus;
    return switch (epoch) {
      // pre-1755: all buildings stand in their full glory.
      TimePeriod.pre1755 => (POIRenderMode.simpleMarker, 1.0),

      // earthquake: destroyed POIs are ghostly, damaged POIs are dimmed.
      TimePeriod.earthquake => switch (status) {
        'destroyed' => (POIRenderMode.simpleMarker, 0.45),
        'damaged' => (POIRenderMode.simpleMarker, 0.70),
        _ => (POIRenderMode.simpleMarker, 1.0),
      },

      // pombalina / today: destroyed buildings are gone (hidden).
      TimePeriod.pombalina || TimePeriod.today => switch (status) {
        'destroyed' => (POIRenderMode.hidden, 0.0),
        _ => (POIRenderMode.simpleMarker, 1.0),
      },
    };
  }

  /// Comparator: sorts by category tier, then by POI.priority, then by id.
  ///
  /// Category tier: power(0) > religious(1) > civil(2) > maritime(3) > residential(4).
  /// Within the same category tier, poi.priority (1 = most important, 5 = least)
  /// is used so the JSON-configured importance order is respected when the list
  /// is capped or the label-overlap rule fires.
  static int _compareByPriority(POIRenderSpec a, POIRenderSpec b) {
    final ca = _categoryPriority(a.poi.category);
    final cb = _categoryPriority(b.poi.category);
    if (ca != cb) return ca.compareTo(cb);
    // Within the same category, lower poi.priority number wins.
    if (a.poi.priority != b.poi.priority) {
      return a.poi.priority.compareTo(b.poi.priority);
    }
    return a.poi.id.compareTo(b.poi.id);
  }

  /// Lower number = higher priority.
  static int _categoryPriority(String category) => switch (category) {
    // New 8-type vocabulary
    'military' => 0,
    'royal' => 1,
    'religious' => 2,
    'civic' => 3,
    'maritime' => 4,
    'infrastructure' => 5,
    'landscape' => 6,
    'commerce' => 7,
    // Legacy vocabulary (backward compat with old JSON / tests)
    'power' => 1,
    'civil' => 3,
    'residential' => 6,
    _ => 8, // unknown category — lowest priority
  };

  /// Hides labels of lower-priority markers that are too close to a
  /// higher-priority one.
  ///
  /// Iterates the list in priority order (already sorted by [_compareByPriority]).
  /// For each spec, checks whether any already-accepted spec is within
  /// [kPOILabelHideThresholdDp] of it. If so, the new spec gets
  /// [showLabel] = false.
  ///
  /// The dot and tap area are unaffected.
  List<POIRenderSpec> _applyLabelOverlapRule(
    List<POIRenderSpec> sorted,
    double panelW,
    double panelH,
  ) {
    final List<Offset> labelShownPositions = [];
    final List<POIRenderSpec> result = [];

    for (final spec in sorted) {
      final pos = Offset(spec.poi.x * panelW, spec.poi.y * panelH);
      bool tooClose = false;

      for (final shown in labelShownPositions) {
        final dx = pos.dx - shown.dx;
        final dy = pos.dy - shown.dy;
        final distDp = math.sqrt(dx * dx + dy * dy);
        if (distDp < kPOILabelHideThresholdDp) {
          tooClose = true;
          break;
        }
      }

      if (tooClose) {
        // Keep the dot but hide the label.
        result.add(
          POIRenderSpec(
            poi: spec.poi,
            mode: spec.mode,
            opacity: spec.opacity,
            lodScale: spec.lodScale,
            showLabel: false,
          ),
        );
        // Do NOT add to labelShownPositions — the dot still occupies space
        // but its label was already hidden so we don't protect its label radius.
      } else {
        labelShownPositions.add(pos);
        result.add(spec); // showLabel remains true (default)
      }
    }

    return result;
  }
}
