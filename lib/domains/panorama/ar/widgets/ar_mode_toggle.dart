import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/utils/i18n/extensions/context_extensions.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';
import '../providers/panorama_ar_providers.dart';

/// Full-width AR mode toggle card.
///
/// Matches the Variant A design from ar_switch.html:
/// - 72×40 dp pill track with sliding thumb
/// - Green glow when AR is active, grey when inactive
/// - Title: "AR Camera" | Subtitle: "ACTIVE · SCANNING" / "INACTIVE"
/// - Blinking scan dot on the right edge when active
///
/// Positioned by the parent [Stack] at bottom-right. Keeps class name
/// [ARModeToggle] for test compatibility.
class ARModeToggle extends ConsumerStatefulWidget {
  const ARModeToggle({super.key});

  @override
  ConsumerState<ARModeToggle> createState() => _ARModeToggleState();
}

class _ARModeToggleState extends ConsumerState<ARModeToggle>
    with TickerProviderStateMixin {
  // Blink animation for the scan dot when active.
  late final AnimationController _blinkController;
  late final Animation<double> _blinkOpacity;

  @override
  void initState() {
    super.initState();
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _blinkOpacity = Tween<double>(begin: 0.25, end: 1.0).animate(
      CurvedAnimation(parent: _blinkController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _blinkController.dispose();
    super.dispose();
  }

  // ── Colors ─────────────────────────────────────────────────────────────────
  // AR overlay: these are intentional branding colors, not theme semantic colors.
  static const Color _trackOnColor = Color(0xFF16a34a); // green-600
  static const Color _scanDotColor = Color(0xFF4ade80); // green-400
  static const Color _cardBg = Color(0xEB0A0906); // dark glass
  static const Color _cardBorder = Color(0x33C9973A); // gold tint border
  static const Color _subtitleOn = Color(0xFF86efac); // green-300
  static const Color _subtitleOff = Color(0xFF6b7280); // grey-500

  @override
  Widget build(BuildContext context) {
    final isLive = ref.watch(
      panoramaARControllerProvider.select((s) => s.isLiveMode),
    );

    final semanticLabel = ref.tr(
      t(
        pt: 'Modo: ${isLive ? 'Camara AR activa' : 'Painel inactivo'}',
        en: 'Mode: ${isLive ? 'AR Camera active' : 'Panel inactive'}',
        es: 'Modo: ${isLive ? 'Camara AR activa' : 'Panel inactivo'}',
      ),
    );

    return Semantics(
      button: true,
      label: semanticLabel,
      toggled: isLive,
      child: GestureDetector(
        onTap: () {
          ref.read(panoramaARControllerProvider.notifier).setLiveMode(!isLive);
        },
        child: Container(
          // Card shell — full width capped at 280 dp
          constraints: const BoxConstraints(maxWidth: 280),
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.md,
            vertical: Spacing.sm,
          ),
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: BorderRadius.circular(RadiusTokens.lg),
            border: Border.all(color: _cardBorder, width: 1.0),
            boxShadow: [
              if (isLive)
                BoxShadow(
                  // AR overlay: green glow is intentional visual affordance.
                  color: _trackOnColor.withValues(alpha: 0.25),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Track ────────────────────────────────────────────────────
              _Track(isOn: isLive),

              const SizedBox(width: Spacing.md),

              // ── Labels ───────────────────────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      ref.tr(
                        t(pt: 'Câmara AR', en: 'AR Camera', es: 'Cámara AR'),
                      ),
                      style: context.labelLarge.copyWith(
                        // AR overlay: white title is intentional.
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isLive
                          ? ref.tr(
                              t(
                                pt: 'ACTIVO · A SCANNEAR',
                                en: 'ACTIVE · SCANNING',
                                es: 'ACTIVO · ESCANEANDO',
                              ),
                            )
                          : ref.tr(
                              t(pt: 'INACTIVO', en: 'INACTIVE', es: 'INACTIVO'),
                            ),
                      style: context.labelSmall.copyWith(
                        color: isLive ? _subtitleOn : _subtitleOff,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // ── Scan dot (blinks when active) ────────────────────────────
              SizedBox(
                width: 8,
                height: 8,
                child: AnimatedBuilder(
                  animation: _blinkOpacity,
                  builder: (_, __) => Opacity(
                    opacity: isLive ? _blinkOpacity.value : 0.0,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: _scanDotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Track widget ──────────────────────────────────────────────────────────────

/// Animated pill track with sliding white thumb.
class _Track extends StatelessWidget {
  const _Track({required this.isOn});

  final bool isOn;

  static const double _trackW = 72.0;
  static const double _trackH = 40.0;
  static const double _thumbSize = 32.0;
  static const double _thumbPad = 4.0;

  @override
  Widget build(BuildContext context) {
    // AR overlay: track colors are intentional branding — not theme semantic colors.
    const Color trackOnColor = Color(0xFF16a34a);
    const Color trackOffColor = Color(0xFF3a3a3a);

    final double thumbLeft = isOn
        ? _trackW - _thumbSize - _thumbPad
        : _thumbPad;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: AnimationTokens.luxurySpring,
      width: _trackW,
      height: _trackH,
      decoration: BoxDecoration(
        color: isOn ? trackOnColor : trackOffColor,
        borderRadius: BorderRadius.circular(_trackH / 2),
      ),
      child: Stack(
        children: [
          AnimatedPositioned(
            duration: const Duration(milliseconds: 400),
            curve: AnimationTokens.luxurySpring,
            left: thumbLeft,
            top: _thumbPad,
            child: Container(
              width: _thumbSize,
              height: _thumbSize,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    // AR overlay: drop shadow on thumb is intentional.
                    color: Color(0x33000000),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
