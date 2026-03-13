// =============================================================================
// POI VISIBILITY SERVICE — UNIT TESTS (Layer 1)
// =============================================================================
//
// Pure unit tests: no Flutter widgets, no providers, no image loading.
// POIVisibilityService is a stateless pure function — instantiated directly.
//
// Run with:
//   flutter test lib/domains/panorama/test/unit/poi_visibility_service_test.dart
//
// =============================================================================

// ignore_for_file: depend_on_referenced_packages

import 'package:flutter_test/flutter_test.dart';
import 'package:grande_panorama_ar/ar_core/viewport/viewport_state.dart';
import 'package:grande_panorama_ar/domains/panorama/models/poi.dart';
import 'package:grande_panorama_ar/domains/panorama/services/poi_visibility_service.dart';
import 'package:grande_panorama_ar/domains/timeline/models/time_period.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';

// ── Fixtures ─────────────────────────────────────────────────────────────────

const _kService = POIVisibilityService();
const _kConfigPhase1 = POIVisibilityConfig.phase1();

/// Default viewport: full zoom-out, offline mode.
final _vp = ViewportState.initial();

/// Helper to make a POI with explicit fields.
POI _poi({
  required String id,
  String category = 'civil',
  String survivalStatus = 'intact',
  double x = 0.5,
  double y = 0.5,
}) => POI(
  id: id,
  name: TranslatableString(pt: 'POI $id', en: 'POI $id'),
  category: category,
  x: x,
  y: y,
  description: const TranslatableString(pt: '', en: ''),
  survivalStatus: survivalStatus,
);

// ── Test POI sets ─────────────────────────────────────────────────────────────

/// 3 POIs: intact power, damaged civil, destroyed religious — spread apart.
List<POI> _smallSet() => [
  _poi(id: '1', category: 'power', survivalStatus: 'intact', x: 0.1, y: 0.1),
  _poi(id: '2', category: 'civil', survivalStatus: 'damaged', x: 0.5, y: 0.5),
  _poi(
    id: '3',
    category: 'religious',
    survivalStatus: 'destroyed',
    x: 0.9,
    y: 0.9,
  ),
];

void main() {
  // ──────────────────────────────────────────────────────────────────────────
  // Empty input
  // ──────────────────────────────────────────────────────────────────────────
  group('empty input', () {
    test('returns empty list without crash', () {
      final result = _kService.computeVisible(
        allPois: [],
        viewport: _vp,
        epoch: TimePeriod.pre1755,
        config: _kConfigPhase1,
      );
      expect(result, isEmpty);
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // pre1755 epoch
  // ──────────────────────────────────────────────────────────────────────────
  group('pre1755 epoch', () {
    test('all POIs visible', () {
      final pois = _smallSet();
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.pre1755,
        config: _kConfigPhase1,
      );
      expect(result.where((s) => s.mode != POIRenderMode.hidden), hasLength(3));
    });

    test('all POIs have opacity 1.0', () {
      final pois = _smallSet();
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.pre1755,
        config: _kConfigPhase1,
      );
      for (final spec in result) {
        expect(
          spec.opacity,
          1.0,
          reason: 'pre1755: all POIs should be fully opaque',
        );
      }
    });

    test('all visible POIs have simpleMarker mode', () {
      final pois = _smallSet();
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.pre1755,
        config: _kConfigPhase1,
      );
      for (final spec in result) {
        expect(spec.mode, POIRenderMode.simpleMarker);
      }
    });

    test('includes destroyed POIs (they exist in 1755)', () {
      final pois = [
        _poi(id: 'a', survivalStatus: 'destroyed'),
        _poi(id: 'b', survivalStatus: 'intact'),
      ];
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.pre1755,
        config: _kConfigPhase1,
      );
      expect(result, hasLength(2));
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // earthquake epoch
  // ──────────────────────────────────────────────────────────────────────────
  group('earthquake epoch', () {
    test('all 3 POIs are visible (none hidden)', () {
      final pois = _smallSet();
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.earthquake,
        config: _kConfigPhase1,
      );
      expect(result.where((s) => s.mode != POIRenderMode.hidden), hasLength(3));
    });

    test('destroyed POI has opacity 0.45', () {
      final pois = [_poi(id: 'd', survivalStatus: 'destroyed', x: 0.1, y: 0.1)];
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.earthquake,
        config: _kConfigPhase1,
      );
      expect(result.first.opacity, closeTo(0.45, 0.001));
    });

    test('damaged POI has opacity 0.70', () {
      final pois = [_poi(id: 'dam', survivalStatus: 'damaged', x: 0.1, y: 0.1)];
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.earthquake,
        config: _kConfigPhase1,
      );
      expect(result.first.opacity, closeTo(0.70, 0.001));
    });

    test('intact POI has opacity 1.0', () {
      final pois = [_poi(id: 'i', survivalStatus: 'intact', x: 0.1, y: 0.1)];
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.earthquake,
        config: _kConfigPhase1,
      );
      expect(result.first.opacity, 1.0);
    });

    test('all visible POIs have simpleMarker mode', () {
      final pois = _smallSet();
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.earthquake,
        config: _kConfigPhase1,
      );
      for (final spec in result) {
        expect(spec.mode, POIRenderMode.simpleMarker);
      }
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // pombalina epoch
  // ──────────────────────────────────────────────────────────────────────────
  group('pombalina epoch', () {
    test('destroyed POIs are hidden', () {
      final pois = [
        _poi(id: 'destroyed', survivalStatus: 'destroyed', x: 0.1, y: 0.1),
      ];
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.pombalina,
        config: _kConfigPhase1,
      );
      expect(result, isEmpty, reason: 'Destroyed POIs should be filtered out');
    });

    test('damaged POIs are visible with opacity 1.0', () {
      final pois = [
        _poi(id: 'damaged', survivalStatus: 'damaged', x: 0.1, y: 0.1),
      ];
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.pombalina,
        config: _kConfigPhase1,
      );
      expect(result, hasLength(1));
      expect(result.first.opacity, 1.0);
      expect(result.first.mode, POIRenderMode.simpleMarker);
    });

    test('intact POIs are visible with opacity 1.0', () {
      final pois = [
        _poi(id: 'intact', survivalStatus: 'intact', x: 0.1, y: 0.1),
      ];
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.pombalina,
        config: _kConfigPhase1,
      );
      expect(result, hasLength(1));
      expect(result.first.opacity, 1.0);
    });

    test('result excludes destroyed, includes others', () {
      final pois =
          _smallSet(); // 1 intact power, 1 damaged civil, 1 destroyed religious
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.pombalina,
        config: _kConfigPhase1,
      );
      // destroyed religious is filtered → 2 remain
      expect(result, hasLength(2));
      expect(result.map((s) => s.poi.id), isNot(contains('3')));
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // today epoch — same as pombalina for filtering
  // ──────────────────────────────────────────────────────────────────────────
  group('today epoch', () {
    test('destroyed POIs are hidden', () {
      final pois = [
        _poi(id: 'destroyed', survivalStatus: 'destroyed', x: 0.1, y: 0.1),
      ];
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.today,
        config: _kConfigPhase1,
      );
      expect(result, isEmpty);
    });

    test('intact POIs are visible', () {
      final pois = [
        _poi(id: 'intact', survivalStatus: 'intact', x: 0.1, y: 0.1),
      ];
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.today,
        config: _kConfigPhase1,
      );
      expect(result, hasLength(1));
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // Phase 1 config: simpleMarker only, no 3D
  // ──────────────────────────────────────────────────────────────────────────
  group('POIVisibilityConfig.phase1', () {
    test('maxMarkersOverview is 30', () {
      expect(_kConfigPhase1.maxMarkersOverview, 30);
    });

    test('maxModels3DClose is 0', () {
      expect(_kConfigPhase1.maxModels3DClose, 0);
    });

    test('maxModels3DIntimate is 0', () {
      expect(_kConfigPhase1.maxModels3DIntimate, 0);
    });

    test('30 POIs all visible at overview zoom', () {
      final pois = List.generate(
        30,
        (i) => _poi(
          id: '$i',
          survivalStatus: 'intact',
          x: (i % 10) * 0.1,
          y: (i ~/ 10) * 0.33,
        ),
      );
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp, // zoomLevel=1.0 → overview tier
        epoch: TimePeriod.pre1755,
        config: _kConfigPhase1,
      );
      // All 30 are visible (phase1 cap = 30); some may have showLabel=false
      // due to overlap rule but mode is never hidden
      expect(
        result.where((s) => s.mode != POIRenderMode.hidden),
        hasLength(30),
      );
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // Priority sort
  // ──────────────────────────────────────────────────────────────────────────
  group('category priority sort', () {
    test('power POI comes before residential POI in result', () {
      final pois = [
        _poi(id: 'r', category: 'residential', x: 0.1, y: 0.1),
        _poi(id: 'p', category: 'power', x: 0.9, y: 0.9),
      ];
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.pre1755,
        config: _kConfigPhase1,
      );
      expect(result.first.poi.category, 'power');
    });

    test(
      'priority order: power < religious < civil < maritime < residential',
      () {
        final pois = [
          _poi(id: '5', category: 'residential', x: 0.05, y: 0.1),
          _poi(id: '4', category: 'maritime', x: 0.15, y: 0.1),
          _poi(id: '3', category: 'civil', x: 0.25, y: 0.1),
          _poi(id: '2', category: 'religious', x: 0.35, y: 0.1),
          _poi(id: '1', category: 'power', x: 0.45, y: 0.1),
        ];
        final result = _kService.computeVisible(
          allPois: pois,
          viewport: _vp,
          epoch: TimePeriod.pre1755,
          config: _kConfigPhase1,
        );
        expect(result[0].poi.category, 'power');
        expect(result[1].poi.category, 'religious');
        expect(result[2].poi.category, 'civil');
        expect(result[3].poi.category, 'maritime');
        expect(result[4].poi.category, 'residential');
      },
    );
  });

  // ──────────────────────────────────────────────────────────────────────────
  // Label overlap rule
  // ──────────────────────────────────────────────────────────────────────────
  group('label overlap rule', () {
    test('two identical-position markers: lower-priority loses its label', () {
      // Place two POIs at same position (0, 0) — zero distance → below threshold
      final pois = [
        _poi(id: 'p', category: 'power', x: 0.0, y: 0.0),
        _poi(id: 'r', category: 'religious', x: 0.0, y: 0.0),
      ];
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.pre1755,
        config: _kConfigPhase1,
      );
      expect(result, hasLength(2));
      // power has priority → its label is shown
      final powerSpec = result.firstWhere((s) => s.poi.id == 'p');
      final religiousSpec = result.firstWhere((s) => s.poi.id == 'r');
      expect(powerSpec.showLabel, isTrue);
      expect(religiousSpec.showLabel, isFalse);
    });

    test('two well-separated markers: both labels shown', () {
      // At zoom 1.0 and 2393px wide, 0.1 apart = ~240dp >> 40dp threshold
      final pois = [
        _poi(id: 'a', category: 'power', x: 0.0, y: 0.0),
        _poi(id: 'b', category: 'religious', x: 0.5, y: 0.5),
      ];
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.pre1755,
        config: _kConfigPhase1,
      );
      for (final spec in result) {
        expect(
          spec.showLabel,
          isTrue,
          reason: 'Well-separated markers should keep their labels',
        );
      }
    });

    test('dot is never hidden by overlap rule', () {
      // Even when showLabel=false, mode is still simpleMarker (not hidden)
      final pois = [
        _poi(id: 'a', category: 'power', x: 0.0, y: 0.0),
        _poi(id: 'b', category: 'religious', x: 0.0, y: 0.0),
      ];
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.pre1755,
        config: _kConfigPhase1,
      );
      for (final spec in result) {
        expect(
          spec.mode,
          POIRenderMode.simpleMarker,
          reason: 'Overlap rule only hides labels — dots remain visible',
        );
      }
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // LODTier via viewportState
  // ──────────────────────────────────────────────────────────────────────────
  group('LODTier integration', () {
    test('overview tier uses maxMarkersOverview limit', () {
      // Create 35 POIs spread out (won't hit label overlap threshold at zoom 1)
      final pois = List.generate(
        35,
        (i) => _poi(id: '$i', x: (i % 7) * 0.14, y: (i ~/ 7) * 0.25),
      );
      final vpOverview = ViewportState.initial(); // zoomLevel=1 → overview
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: vpOverview,
        epoch: TimePeriod.pre1755,
        config: _kConfigPhase1, // maxMarkersOverview=30
      );
      // 35 POIs but max is 30 → capped at 30
      expect(result, hasLength(30));
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // MarkerScaleTier — enum properties
  // ──────────────────────────────────────────────────────────────────────────
  group('MarkerScaleTier enum', () {
    test('large: sizeDp=48, showIcon=true, labelEligible=true', () {
      expect(MarkerScaleTier.large.sizeDp, 48.0);
      expect(MarkerScaleTier.large.showIcon, isTrue);
      expect(MarkerScaleTier.large.labelEligible, isTrue);
    });

    test('medium: sizeDp=36, showIcon=true, labelEligible=true', () {
      expect(MarkerScaleTier.medium.sizeDp, 36.0);
      expect(MarkerScaleTier.medium.showIcon, isTrue);
      expect(MarkerScaleTier.medium.labelEligible, isTrue);
    });

    test('small: sizeDp=24, showIcon=false, labelEligible=false', () {
      expect(MarkerScaleTier.small.sizeDp, 24.0);
      expect(MarkerScaleTier.small.showIcon, isFalse);
      expect(MarkerScaleTier.small.labelEligible, isFalse);
    });

    test('micro: sizeDp=16, showIcon=false, labelEligible=false', () {
      expect(MarkerScaleTier.micro.sizeDp, 16.0);
      expect(MarkerScaleTier.micro.showIcon, isFalse);
      expect(MarkerScaleTier.micro.labelEligible, isFalse);
    });

    test('four tiers all have distinct sizeDp values', () {
      final sizes = MarkerScaleTier.values.map((t) => t.sizeDp).toSet();
      expect(sizes.length, 4);
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // LOD tier assignment by priority rank
  // ──────────────────────────────────────────────────────────────────────────
  group('LOD tier assignment', () {
    // Build 30 spread-out POIs so no labels are suppressed by overlap rule.
    List<POI> _spread(int count) => List.generate(
      count,
      (i) => _poi(
        id: '$i',
        category: 'civil',
        x: (i % 10) * 0.09 + 0.01,
        y: (i ~/ 10) * 0.25 + 0.01,
      ),
    );

    test('first 5 POIs get large tier', () {
      final result = _kService.computeVisible(
        allPois: _spread(10),
        viewport: _vp,
        epoch: TimePeriod.pre1755,
        config: _kConfigPhase1,
      );
      for (var i = 0; i < 5; i++) {
        expect(
          result[i].lodScale,
          MarkerScaleTier.large,
          reason: 'rank $i should be large',
        );
      }
    });

    test('ranks 5–9 get medium tier', () {
      final result = _kService.computeVisible(
        allPois: _spread(10),
        viewport: _vp,
        epoch: TimePeriod.pre1755,
        config: _kConfigPhase1,
      );
      for (var i = 5; i < 10; i++) {
        expect(
          result[i].lodScale,
          MarkerScaleTier.medium,
          reason: 'rank $i should be medium',
        );
      }
    });

    test('ranks 15–34 get small tier', () {
      final result = _kService.computeVisible(
        allPois: _spread(30),
        viewport: _vp,
        epoch: TimePeriod.pre1755,
        config: _kConfigPhase1,
      );
      for (var i = 15; i < 30; i++) {
        expect(
          result[i].lodScale,
          MarkerScaleTier.small,
          reason: 'rank $i should be small',
        );
      }
    });

    test('small/micro tiers have showLabel=false', () {
      final result = _kService.computeVisible(
        allPois: _spread(30),
        viewport: _vp,
        epoch: TimePeriod.pre1755,
        config: _kConfigPhase1,
      );
      for (final spec in result.where(
        (s) =>
            s.lodScale == MarkerScaleTier.small ||
            s.lodScale == MarkerScaleTier.micro,
      )) {
        expect(
          spec.showLabel,
          isFalse,
          reason: '${spec.lodScale} tier must suppress label',
        );
      }
    });

    test('large/medium tiers have showLabel=true when not overlapping', () {
      // Use spread-out positions so no overlap suppression fires.
      final result = _kService.computeVisible(
        allPois: _spread(10),
        viewport: _vp,
        epoch: TimePeriod.pre1755,
        config: _kConfigPhase1,
      );
      for (final spec in result.where(
        (s) =>
            s.lodScale == MarkerScaleTier.large ||
            s.lodScale == MarkerScaleTier.medium,
      )) {
        expect(
          spec.showLabel,
          isTrue,
          reason: '${spec.lodScale} tier with no overlap should show label',
        );
      }
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // New 8-type category priority vocabulary
  // ──────────────────────────────────────────────────────────────────────────
  group('8-type category priority', () {
    // military(0) < royal(1) < religious(2) < civic(3) < maritime(4)
    // < infrastructure(5) < landscape(6) < commerce(7)
    const orderedCategories = [
      'military',
      'royal',
      'religious',
      'civic',
      'maritime',
      'infrastructure',
      'landscape',
      'commerce',
    ];

    test('all 8 types sorted correctly by priority', () {
      // Place all POIs at distinct spread positions to avoid label overlap.
      final pois = orderedCategories.reversed
          .toList()
          .asMap()
          .entries
          .map(
            (e) => _poi(
              id: e.value,
              category: e.value,
              x: e.key * 0.11 + 0.01,
              y: 0.1,
            ),
          )
          .toList();

      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.pre1755,
        config: _kConfigPhase1,
      );

      // Extract category order from result.
      final resultOrder = result.map((s) => s.poi.category).toList();
      expect(resultOrder, orderedCategories);
    });

    test('military comes before royal', () {
      final pois = [
        _poi(id: 'r', category: 'royal', x: 0.1, y: 0.1),
        _poi(id: 'm', category: 'military', x: 0.9, y: 0.1),
      ];
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.pre1755,
        config: _kConfigPhase1,
      );
      expect(result.first.poi.category, 'military');
    });

    test('commerce is last (lowest priority)', () {
      final pois = [
        _poi(id: 'c', category: 'commerce', x: 0.1, y: 0.1),
        _poi(id: 'l', category: 'landscape', x: 0.5, y: 0.1),
        _poi(id: 'm', category: 'military', x: 0.9, y: 0.1),
      ];
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.pre1755,
        config: _kConfigPhase1,
      );
      expect(result.last.poi.category, 'commerce');
      expect(result.first.poi.category, 'military');
    });

    test('legacy "power" maps to same priority as "royal"', () {
      // Both 'power' and 'royal' have priority 1 → stable id sort decides
      final pois = [
        _poi(id: 'royal_a', category: 'royal', x: 0.1, y: 0.1),
        _poi(id: 'power_b', category: 'power', x: 0.9, y: 0.1),
      ];
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.pre1755,
        config: _kConfigPhase1,
      );
      // Both should appear; neither is hidden.
      expect(result, hasLength(2));
      final categories = result.map((s) => s.poi.category).toSet();
      expect(categories, containsAll(['royal', 'power']));
    });

    test('unknown category gets lowest priority (below commerce)', () {
      final pois = [
        _poi(id: 'unknown', category: 'unknown_xyz', x: 0.1, y: 0.1),
        _poi(id: 'commerce', category: 'commerce', x: 0.9, y: 0.1),
      ];
      final result = _kService.computeVisible(
        allPois: pois,
        viewport: _vp,
        epoch: TimePeriod.pre1755,
        config: _kConfigPhase1,
      );
      expect(result.first.poi.category, 'commerce');
      expect(result.last.poi.category, 'unknown_xyz');
    });
  });

  // ──────────────────────────────────────────────────────────────────────────
  // POIRenderSpec toString (smoke)
  // ──────────────────────────────────────────────────────────────────────────
  group('POIRenderSpec toString', () {
    test('includes poi.id, mode, opacity, lodScale, showLabel', () {
      final spec = POIRenderSpec(
        poi: _poi(id: 'test'),
        mode: POIRenderMode.simpleMarker,
        opacity: 1.0,
        lodScale: MarkerScaleTier.large,
        showLabel: true,
      );
      final str = spec.toString();
      expect(str, contains('test'));
      expect(str, contains('simpleMarker'));
      expect(str, contains('1.0'));
      expect(str, contains('large'));
    });
  });
}
