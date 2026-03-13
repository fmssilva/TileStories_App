import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import '../../../../utils/i18n/extensions/context_extensions.dart';
import '../../models/poi.dart';
import '../../services/poi_visibility_service.dart';
import 'marker_icons.dart';

/// AR POI Marker — exact match to poi_markers_style.html spec.
///
/// ## Visual layers (bottom → top)
/// 0. Pulse rings — only when selected; two concentric rings, type-accent color.
/// 1. Body circle — deep-tinted type bg. Border encodes destruction level via
///    color + style + opacity + grayscale. Glass radial highlight top-left.
/// 2. Icon — white/cream parchment centred. Visible at medium+ tiers.
/// 3. Label pill — dark glass with backdrop blur. Selected: gold border.
///
/// Selected: squircle (30 % border-radius), float Y oscillation, pulse rings.
class ARPOIMarker extends StatefulWidget {
  const ARPOIMarker({
    required this.poi,
    required this.onTap,
    required this.lodScale,
    this.isSelected = false,
    this.isVisible = true,
    this.opacity = 1.0,
    this.showLabel = true,
    super.key,
  });

  final POI poi;
  final VoidCallback onTap;

  /// Scale tier — determines marker diameter and icon/label eligibility.
  final MarkerScaleTier lodScale;

  /// When true the marker morphs to a squircle + gold glow.
  final bool isSelected;

  final bool isVisible;

  /// Composited opacity for the whole marker (epoch-driven).
  final double opacity;

  /// Whether to render the text label (label-overlap suppression + tier).
  final bool showLabel;

  @override
  State<ARPOIMarker> createState() => _ARPOIMarkerState();
}

class _ARPOIMarkerState extends State<ARPOIMarker>
    with TickerProviderStateMixin {
  // ── Tap press scale ──────────────────────────────────────────────────────
  late final AnimationController _tapCtrl;
  late final Animation<double> _tapScale;

  // ── Pulse rings (selected only) ───────────────────────────────────────────
  late final AnimationController _ring1Ctrl;
  late final AnimationController _ring2Ctrl;

  // ── Float / bob (selected only) ───────────────────────────────────────────
  late final AnimationController _floatCtrl;
  late final Animation<double> _floatY;

  @override
  void initState() {
    super.initState();

    _tapCtrl = AnimationController(vsync: this, duration: AnimationTokens.fast);
    _tapScale = Tween<double>(
      begin: 1.0,
      end: 1.12,
    ).animate(CurvedAnimation(parent: _tapCtrl, curve: Curves.easeOut));

    // Two rings, same 2.4 s cycle; ring 2 starts delayed by 1.2 s.
    _ring1Ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    _ring2Ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    // Float: Y 0 → -3 dp, 3 s ease-in-out, repeating reverse.
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );
    _floatY = Tween<double>(
      begin: 0.0,
      end: -3.0,
    ).animate(CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));

    if (widget.isSelected) _startSelectedAnimations();
  }

  @override
  void didUpdateWidget(ARPOIMarker old) {
    super.didUpdateWidget(old);
    if (widget.isSelected && !old.isSelected) {
      _startSelectedAnimations();
    } else if (!widget.isSelected && old.isSelected) {
      _stopSelectedAnimations();
    }
  }

  void _startSelectedAnimations() {
    _ring1Ctrl.repeat();
    // Delay ring 2 so the two pulses are offset by half a cycle.
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) _ring2Ctrl.repeat();
    });
    _floatCtrl.repeat(reverse: true);
  }

  void _stopSelectedAnimations() {
    _ring1Ctrl.stop();
    _ring2Ctrl.stop();
    _floatCtrl
      ..stop()
      ..reset();
  }

  @override
  void dispose() {
    _tapCtrl.dispose();
    _ring1Ctrl.dispose();
    _ring2Ctrl.dispose();
    _floatCtrl.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) => _tapCtrl.forward();
  void _onTapUp(TapUpDetails _) {
    _tapCtrl.reverse();
    widget.onTap();
  }

  void _onTapCancel() => _tapCtrl.reverse();

  // ── Destruction spectrum ──────────────────────────────────────────────────
  /// 6 exact colour stops — single source of truth lives in poi.dart.
  static const List<Color> _specColors = kDestructionColors;

  Color _borderColor(int level) {
    final t = level.clamp(0, 100) / 100.0;
    const segs = 5;
    final seg = (t * segs).floor().clamp(0, segs - 1);
    final segT = (t * segs) - seg;
    return Color.lerp(_specColors[seg], _specColors[seg + 1], segT)!;
  }

  /// Dash pattern [on, off] from HTML spec.
  /// null = solid (0–30 %). Thresholds split the 6 HTML stops evenly.
  List<double>? _dashPattern(int level) {
    if (level <= 30) return null; // 0 % + 20 % = solid
    if (level <= 50) return [5.0, 4.0]; // 40 % = dashed 5/4
    if (level <= 70) return [3.0, 3.0]; // 60 % = dashed 3/3
    return [2.0, 4.0]; // 80 % + 100 % = dotted
  }

  /// Border width: 2 dp at micro/small, 2.5 at medium, 3 at large/selected.
  double _borderWidth(bool selected) {
    if (selected) return 3.0;
    return switch (widget.lodScale) {
      MarkerScaleTier.micro => 2.0,
      MarkerScaleTier.small => 2.0,
      MarkerScaleTier.medium => 2.5,
      MarkerScaleTier.large => 3.0,
    };
  }

  /// Whole-marker opacity: 0.72 for ruins (80 %), 0.38 for gone (100 %).
  double _destructionOpacity(int level) {
    if (level >= 90) return 0.38;
    if (level >= 70) return 0.72;
    return 1.0;
  }

  /// Desaturation filter for ruins (25 %) and gone (55 %) states.
  ColorFilter? _grayscaleFilter(int level) {
    // Partial grayscale matrix: lerp between identity and full-gray.
    // Approximation: row weights sum to 1; diagonal = (1-amount)+amount/3,
    //   off-diagonal = amount/3.
    if (level >= 90) {
      // 55 % grayscale
      return const ColorFilter.matrix(<double>[
        0.668,
        0.167,
        0.165,
        0,
        0,
        0.170,
        0.668,
        0.162,
        0,
        0,
        0.170,
        0.166,
        0.664,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
      ]);
    }
    if (level >= 70) {
      // 25 % grayscale
      return const ColorFilter.matrix(<double>[
        0.836,
        0.083,
        0.081,
        0,
        0,
        0.085,
        0.836,
        0.079,
        0,
        0,
        0.085,
        0.082,
        0.833,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
      ]);
    }
    return null;
  }

  // ── Pulse ring builder ────────────────────────────────────────────────────
  Widget _buildRing(AnimationController ctrl, POIType type, double size) {
    return AnimatedBuilder(
      animation: ctrl,
      builder: (_, __) {
        final t = ctrl.value;
        final opacity = (0.7 * (1.0 - t)).clamp(0.0, 1.0);
        final scale = 0.9 + (0.8 * t); // 0.9 → 1.7
        final ringSize = size + 16; // -8 dp inset on each side
        return Positioned(
          top: -8,
          left: -8,
          width: ringSize,
          height: ringSize,
          child: Opacity(
            opacity: opacity,
            child: Transform.scale(
              scale: scale,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: type.accentColor, width: 1.5),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isVisible) return const SizedBox.shrink();

    final double size = widget.lodScale.sizeDp;
    final int dlevel = widget.poi.clampedDestructionLevel;
    final Color bColor = _borderColor(dlevel);
    final List<double>? dashes = _dashPattern(dlevel);
    final POIType type = widget.poi.poiTypeEnum;
    final double bWidth = _borderWidth(widget.isSelected);
    final double destructOpacity = _destructionOpacity(dlevel);
    final ColorFilter? grayscale = _grayscaleFilter(dlevel);

    // Shape: 50 % radius = circle; 30 % = squircle when selected.
    final BorderRadius radius = BorderRadius.circular(
      size * (widget.isSelected ? 0.30 : 0.50),
    );

    // Box shadows: depth + spectrum glow; selected adds extra shadow + ring.
    final List<BoxShadow> shadows = [
      const BoxShadow(
        color: Color(0x55000000),
        blurRadius: 4,
        offset: Offset(0, 2),
      ),
      BoxShadow(
        color: bColor.withValues(alpha: 0.40),
        blurRadius: 10,
        spreadRadius: 0,
      ),
      if (widget.isSelected) ...[
        // HTML: 0 8px 28px rgba(0,0,0,.65)
        const BoxShadow(
          color: Color(0xA6000000),
          blurRadius: 28,
          offset: Offset(0, 8),
        ),
        // HTML: 0 0 0 2px rgba(255,255,255,.12)
        const BoxShadow(
          color: Color(0x1FFFFFFF),
          blurRadius: 0,
          spreadRadius: 2,
        ),
      ],
    ];

    // ── Marker body ───────────────────────────────────────────────────────
    Widget body = SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Pulse rings behind body (selected only).
          if (widget.isSelected) ...[
            _buildRing(_ring1Ctrl, type, size),
            _buildRing(_ring2Ctrl, type, size),
          ],

          // Background fill + shadows.
          Positioned.fill(
            child: AnimatedContainer(
              duration: AnimationTokens.slow,
              curve: AnimationTokens.luxurySpring,
              decoration: BoxDecoration(
                // Vivid accentColor fill — same as the legend TypeCell so
                // the AR marker and the legend are visually consistent.
                // Each type has a distinct, saturated color making all 8
                // types immediately distinguishable on the panorama.
                color: type.accentColor,
                borderRadius: radius,
                boxShadow: shadows,
              ),
            ),
          ),

          // Glass inner highlight: radial-gradient top-left (HTML ::after).
          Positioned.fill(
            child: AnimatedContainer(
              duration: AnimationTokens.slow,
              curve: AnimationTokens.luxurySpring,
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: const RadialGradient(
                  center: Alignment(-0.4, -0.5),
                  radius: 0.75,
                  colors: [
                    Color(0x2DFFFFFF), // 18 % white highlight
                    Color(0x00FFFFFF),
                  ],
                ),
              ),
            ),
          ),

          // Dashed/solid border — separate painter avoids shadow clipping.
          Positioned.fill(
            child: AnimatedContainer(
              duration: AnimationTokens.slow,
              curve: AnimationTokens.luxurySpring,
              child: CustomPaint(
                painter: _BorderPainter(
                  radius: radius,
                  color: bColor,
                  width: bWidth,
                  dashPattern: dashes,
                ),
              ),
            ),
          ),

          // Icon — visible at medium + large tiers only.
          // White icon on vivid accentColor background — matches legend TypeCell.
          if (widget.lodScale.showIcon)
            Center(
              child: ARPOIMarkerIcon(
                iconKey: type.iconKey,
                color: Colors.white,
                size: size * 0.52,
              ),
            ),
        ],
      ),
    );

    // Apply grayscale filter for ruins/gone.
    if (grayscale != null) {
      body = ColorFiltered(colorFilter: grayscale, child: body);
    }

    // ── Tap scale + selected scale ────────────────────────────────────────
    Widget markerWidget = ScaleTransition(
      scale: _tapScale,
      child: AnimatedScale(
        scale: widget.isSelected ? 1.15 : 1.0,
        duration: AnimationTokens.slow,
        curve: AnimationTokens.luxurySpring,
        child: body,
      ),
    );

    // Float animation when selected.
    if (widget.isSelected) {
      markerWidget = AnimatedBuilder(
        animation: _floatY,
        builder: (_, child) =>
            Transform.translate(offset: Offset(0, _floatY.value), child: child),
        child: markerWidget,
      );
    }

    final bool showLabel = widget.showLabel && widget.lodScale.labelEligible;

    Widget marker = GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: RepaintBoundary(
        child: Container(
          constraints: BoxConstraints(maxWidth: math.max(size + 16, 100)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              markerWidget,
              if (showLabel) ...[
                const SizedBox(height: Spacing.xs),
                _MarkerLabel(poi: widget.poi, isSelected: widget.isSelected),
              ],
            ],
          ),
        ),
      ),
    );

    // Combine epoch opacity with destruction-driven opacity.
    final double totalOpacity = widget.opacity * destructOpacity;
    if (totalOpacity < 0.999) {
      return Opacity(opacity: totalOpacity.clamp(0.0, 1.0), child: marker);
    }
    return marker;
  }
}

// ── Marker label ──────────────────────────────────────────────────────────────

/// Matches HTML .poi-label spec:
///   bg: rgba(6,5,3,0.82); backdrop-filter: blur(8px); border: rgba(255,255,255,0.09)
///   font: DM Sans 10dp w500; color: rgba(240,230,204,0.88); max-2-lines.
///   Selected: bg rgba(8,6,2,0.92), border gold rgba(201,151,58,0.25), w600, .96.
class _MarkerLabel extends ConsumerWidget {
  const _MarkerLabel({required this.poi, required this.isSelected});

  final POI poi;
  final bool isSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.tr(poi.name);
    return AnimatedContainer(
      duration: AnimationTokens.fast,
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xEB080602) // AR overlay: rgba(8,6,2,0.92)
            : const Color(0xD1060503), // AR overlay: rgba(6,5,3,0.82)
        borderRadius: RadiusTokens.radiusSm,
        border: Border.all(
          color: isSelected
              ? const Color(0x40C9973A) // gold tint when selected
              : const Color(0x17FFFFFF), // rgba(255,255,255,0.09)
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x73000000),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        name,
        style: TextStyle(
          color: isSelected
              ? const Color(0xF5F0E6CC) // parchment .96
              : const Color(0xE0F0E6CC), // parchment .88
          fontSize: 10,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          letterSpacing: 0.1,
          height: 1.3,
        ),
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

// ── Border painter ────────────────────────────────────────────────────────────

/// Paints solid, dashed, or dotted border on a rounded rectangle.
/// Kept separate from the body Container so dash gaps don't clip shadows.
class _BorderPainter extends CustomPainter {
  const _BorderPainter({
    required this.radius,
    required this.color,
    required this.width,
    this.dashPattern,
  });

  final BorderRadius radius;
  final Color color;
  final double width;
  final List<double>? dashPattern; // null = solid

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;

    final rrect = radius.toRRect(
      Rect.fromLTWH(
        width / 2,
        width / 2,
        size.width - width,
        size.height - width,
      ),
    );

    if (dashPattern == null) {
      canvas.drawRRect(rrect, paint);
      return;
    }

    _drawDashed(canvas, Path()..addRRect(rrect), paint, dashPattern!);
  }

  static void _drawDashed(
    Canvas canvas,
    Path path,
    Paint paint,
    List<double> pattern,
  ) {
    final double on = pattern[0];
    final double off = pattern[1];
    for (final metric in path.computeMetrics()) {
      double dist = 0.0;
      bool draw = true;
      while (dist < metric.length) {
        final double len = draw ? on : off;
        final double end = (dist + len).clamp(0.0, metric.length);
        if (draw) canvas.drawPath(metric.extractPath(dist, end), paint);
        dist = end;
        if (dist >= metric.length) break;
        draw = !draw;
      }
    }
  }

  @override
  bool shouldRepaint(_BorderPainter old) =>
      old.radius != radius ||
      old.color != color ||
      old.width != width ||
      old.dashPattern != dashPattern;
}
