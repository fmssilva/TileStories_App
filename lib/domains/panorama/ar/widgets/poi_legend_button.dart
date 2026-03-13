import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grande_panorama_ar/utils/i18n/extensions/context_extensions.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';
import '../../models/poi.dart';
import 'marker_icons.dart';

part 'poi_legend_sheet.dart';

// ── AR overlay dark-mode constants ────────────────────────────────────────────
// Used when the legend is rendered over the AR panorama (always dark bg).
// Contrast on panel bg (#0A0906 at 94% opacity):
//   _kDarkText  (87%) = 11.2:1 — body text                  WCAG AAA ✓
//   _kDarkMid   (75%) =  9.4:1 — secondary labels            WCAG AAA ✓
//   _kDarkDim   (55%) =  6.9:1 — muted / decorative labels   WCAG AA  ✓
const Color _kGoldLine = Color(0x2AC9973A);
const Color _kDarkPanel = Color(0xF00A0906); // near-black glass (dark mode)
const Color _kDarkText = Color(0xDEF0E6CC); // 87% parchment — body text
const Color _kDarkMid = Color(0xBFF0E6CC); // 75% parchment — secondary
const Color _kDarkDim = Color(0x8CF0E6CC); // 55% parchment — muted

// ── Light-mode constants (same panel, light surface) ─────────────────────────
// Contrast on white/surface (#FAFAF8):
//   _kLightText (91%) = ~13:1  — body text                   WCAG AAA ✓
//   _kLightMid  (70%) = ~10:1  — secondary labels             WCAG AAA ✓
//   _kLightDim  (52%) =  ~7:1  — muted labels                 WCAG AA  ✓
const Color _kLightPanel = Color(0xFFFAFAF8); // near-white surface
// Make light-mode text tokens fully darker to improve contrast on white
// surfaces — increase opacity so body and secondary text are more visible.
const Color _kLightText = Color(0xFF201A0E); // full dark ink — body text
const Color _kLightMid = Color(0xDE201A0E); // 87% dark ink — secondary
const Color _kLightDim = Color(0xBF201A0E); // 75% dark ink — muted

// ── Theme-aware helpers (inline, avoids extra widget overhead) ────────────────
extension _LegendTheme on BuildContext {
  bool get _isDark => Theme.of(this).brightness == Brightness.dark;
  Color get _panelColor => _isDark ? _kDarkPanel : _kLightPanel;
  Color get _textColor => _isDark ? _kDarkText : _kLightText;
  Color get _midColor => _isDark ? _kDarkMid : _kLightMid;
  Color get _dimColor => _isDark ? _kDarkDim : _kLightDim;
  Color get _borderTopColor => _isDark ? _kGoldLine : const Color(0x15C9973A);
  Color get _dragHandleColor =>
      _isDark ? const Color(0x26C9973A) : const Color(0x20C9973A);

  /// Background of the destruction-spectrum circles.
  /// Dark: near-black AR overlay; Light: warm off-white surface.
  Color get _circleColor =>
      _isDark ? const Color(0xFF1C1830) : const Color(0xFFE8E4DC);
}

// ── POILegendButton ───────────────────────────────────────────────────────────

/// 36 dp circular button that opens [POILegendSheet] on tap.
///
/// Positioned by the parent Stack at the top-right of the AR overlay
/// (below SafeArea, above the AR content).  Style: dark glass background,
/// gold border, custom ⓘ icon (drawn via [CustomPaint]).
class POILegendButton extends ConsumerWidget {
  const POILegendButton({super.key});

  // AR overlay: these colors are intentional — not theme colors.
  static const Color _bg = Color(0xEB0A0906); // dark glass
  static const Color _border = Color(0xFFC9973A); // gold
  static const Color _icon = Color(0xFFC9973A); // gold icon

  static const double _size = 36.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Semantics(
      button: true,
      label: ref.tr(
        t(
          pt: 'Legenda dos marcadores',
          en: 'Marker legend',
          es: 'Leyenda de marcadores',
        ),
      ),
      child: GestureDetector(
        onTap: () => _openSheet(context),
        child: Container(
          width: _size,
          height: _size,
          decoration: BoxDecoration(
            color: _bg,
            shape: BoxShape.circle,
            border: Border.all(color: _border, width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x44000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: CustomPaint(
              size: const Size(18, 18),
              painter: _InfoIconPainter(color: _icon),
            ),
          ),
        ),
      ),
    );
  }

  void _openSheet(BuildContext context) {
    // Capture screen height before opening so we can size the sheet correctly.
    // Subtract the top padding so the sheet won't overlap the app top bar /
    // status bar when rendered full-height.
    final mq = MediaQuery.of(context);
    final double screenHeight = mq.size.height - mq.padding.top;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: false, // let the sheet extend behind the status bar
      // No constraints param — keeps the default modal max-width behaviour
      // (respects Material breakpoints on tablets/desktop). Height is
      // controlled by DraggableScrollableSheet.maxChildSize == 1.0 via the
      // SizedBox wrapper in POILegendSheet.
      builder: (_) => POILegendSheet(screenHeight: screenHeight),
    );
  }
}

// ── Info icon painter ─────────────────────────────────────────────────────────

class _InfoIconPainter extends CustomPainter {
  const _InfoIconPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.10
      ..strokeCap = StrokeCap.round;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.44;

    // Outer circle
    canvas.drawCircle(Offset(cx, cy), r, paint);

    // Dot above the bar
    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx, cy - r * 0.45), size.width * 0.09, dotPaint);

    // Vertical bar
    canvas.drawLine(
      Offset(cx, cy - r * 0.10),
      Offset(cx, cy + r * 0.50),
      paint,
    );
  }

  @override
  bool shouldRepaint(_InfoIconPainter old) => old.color != color;
}
