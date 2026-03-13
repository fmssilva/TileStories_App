import 'package:flutter/material.dart';

/// Displays one of 8 POI-type icons using Flutter's built-in Material icons.
///
/// Replaces the previous custom-painter approach with recognisable, bold
/// Material icons that scale cleanly at any size.
///
/// Supported [iconKey] values:
///   `cross`   — Religious   → Icons.church
///   `crown`   — Royal       → Icons.emoji_events
///   `shield`  — Military    → Icons.shield
///   `columns` — Civic       → Icons.account_balance
///   `anchor`  — Maritime    → Icons.anchor
///   `arch`    — Infra       → Icons.architecture
///   `hill`    — Landscape   → Icons.park
///   `scales`  — Commerce    → Icons.storefront
class ARPOIMarkerIcon extends StatelessWidget {
  const ARPOIMarkerIcon({
    super.key,
    required this.iconKey,
    required this.color,
    required this.size,
  });

  /// One of: cross, crown, shield, columns, anchor, arch, hill, scales.
  final String iconKey;

  /// Icon color.
  final Color color;

  /// Size of the icon in dp.
  final double size;

  static IconData _iconData(String key) {
    return switch (key) {
      'cross' => Icons.church,
      'crown' => Icons.emoji_events,
      'shield' => Icons.shield,
      'columns' => Icons.account_balance,
      'anchor' => Icons.anchor,
      'arch' => Icons.architecture,
      'hill' => Icons.park,
      'scales' => Icons.storefront,
      _ => Icons.place,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Icon(_iconData(iconKey), color: color, size: size);
  }
}

// ── ChurchIconPainter ──────────────────────────────────────────────────────────

/// Tiny hand-drawn church icon used inside the destruction-spectrum circles
/// on the POI legend sheet.
///
/// Renders a stroke-only silhouette: vertical spike, round body, two legs,
/// and a base — all scaled to [size] (default 16×16 dp).
class ChurchIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color =
          const Color(0x80F0E6CC) // parchment at 50%
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final double s = size.width;
    final double cx = s * 0.5;

    // Vertical top spike
    canvas.drawLine(Offset(cx, s * 0.06), Offset(cx, s * 0.19), paint);
    // Circle (body of church)
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, s * 0.44),
        width: s * 0.5,
        height: s * 0.5,
      ),
      0,
      3.14159 * 2,
      false,
      paint,
    );
    // Left leg
    canvas.drawLine(
      Offset(s * 0.38, s * 0.69),
      Offset(s * 0.38, s * 0.94),
      paint,
    );
    // Right leg
    canvas.drawLine(
      Offset(s * 0.62, s * 0.69),
      Offset(s * 0.62, s * 0.94),
      paint,
    );
    // Base
    canvas.drawLine(
      Offset(s * 0.31, s * 0.94),
      Offset(s * 0.69, s * 0.94),
      paint,
    );
  }

  @override
  bool shouldRepaint(ChurchIconPainter old) => false;
}
