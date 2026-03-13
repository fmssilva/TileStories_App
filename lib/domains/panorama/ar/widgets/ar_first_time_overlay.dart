import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_tracking_state.dart';
import 'package:grande_panorama_ar/ar_core/viewport/viewport_state.dart';
import 'package:grande_panorama_ar/ar_core/viewport/viewport_state_provider.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/utils/i18n/extensions/context_extensions.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';
import 'package:grande_panorama_ar/utils/prefs/prefs_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/panorama_ar_providers.dart';

/// Onboarding overlay shown once per install in live AR mode.
///
/// Two-step sequence:
///
/// **Step 1** — "Point at the panel"
///   Shown when AR mode is first entered. Auto-advances when AR tracking
///   transitions to [ARTrackingState.tracking].
///
/// **Step 2** — "Tap a building to learn more"
///   Shown after first successful tracking. Dismissed when the user taps
///   any POI marker, or manually via the "Got it" button.
///
/// Persistence: [PrefsKeys.arFirstTimeSeen] (`bool`, default `false`).
/// Once dismissed, the overlay never shows again.
///
/// Not shown in [ViewportMode.offline].
class ARFirstTimeOverlay extends ConsumerStatefulWidget {
  const ARFirstTimeOverlay({super.key});

  @override
  ConsumerState<ARFirstTimeOverlay> createState() => _ARFirstTimeOverlayState();
}

class _ARFirstTimeOverlayState extends ConsumerState<ARFirstTimeOverlay>
    with SingleTickerProviderStateMixin {
  /// Whether the overlay should be shown at all (loaded from prefs).
  bool _visible = false;

  /// Which step is currently active (1 = point at panel, 2 = tap a building).
  int _step = 1;

  late final AnimationController _fadeController;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: AnimationTokens.verySlow,
    );
    _fade = CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut);

    _loadVisibility();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadVisibility() async {
    try {
      final prefs = SharedPreferencesAsync();
      final seen = await prefs.getBool(PrefsKeys.arFirstTimeSeen) ?? false;
      if (!mounted) return;
      if (!seen) {
        setState(() => _visible = true);
        _fadeController.forward();
      }
    } catch (_) {
      // SharedPreferences unavailable (tests / first run). Show overlay by default.
      if (mounted) {
        setState(() => _visible = true);
        _fadeController.forward();
      }
    }
  }

  Future<void> _dismiss() async {
    await _fadeController.reverse();
    if (!mounted) return;
    setState(() => _visible = false);

    try {
      final prefs = SharedPreferencesAsync();
      await prefs.setBool(PrefsKeys.arFirstTimeSeen, true);
    } catch (_) {
      // Best-effort — if prefs fail, overlay might show again next launch.
    }
  }

  void _advanceToStep2() {
    if (!mounted || _step != 1) return;
    setState(() => _step = 2);
  }

  @override
  Widget build(BuildContext context) {
    final viewportMode = ref.watch(viewportStateProvider.select((s) => s.mode));

    // Only show in live AR mode.
    if (viewportMode == ViewportMode.offline) return const SizedBox.shrink();
    if (!_visible) return const SizedBox.shrink();

    // Listen for tracking → auto-advance from step 1 to step 2.
    ref.listen(panoramaARControllerProvider.select((s) => s.trackingState), (
      previous,
      next,
    ) {
      if (_step == 1 &&
          _visible &&
          previous != ARTrackingState.tracking &&
          next == ARTrackingState.tracking) {
        _advanceToStep2();
      }
    });

    return FadeTransition(
      opacity: _fade,
      child: Semantics(
        liveRegion: true,
        child: Container(
          // AR overlay — permitted black semi-transparent backdrop.
          color: Colors.black.withValues(alpha: 0.72), // AR overlay:
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(Spacing.xl3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildStepContent(context),
                  const SizedBox(height: Spacing.xl3),
                  FilledButton(
                    onPressed: _dismiss,
                    child: Text(
                      ref.tr(t(pt: 'Entendido', en: 'Got it', es: 'Entendido')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent(BuildContext context) {
    if (_step == 1) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.phone_android_rounded,
            size: 80,
            color: Colors.white, // AR overlay:
          ),
          const SizedBox(height: Spacing.xl2),
          Text(
            ref.tr(
              t(
                pt: 'Aponte para o painel',
                en: 'Point at the painting',
                es: 'Apunte al cuadro',
              ),
            ),
            style: context.headlineMedium.copyWith(
              color: Colors.white, // AR overlay:
            ),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    // Step 2
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.location_on_rounded, size: 64, color: context.primary),
            Positioned(
              right: 0,
              bottom: 0,
              child: Icon(
                Icons.touch_app_rounded,
                size: 32,
                color: Colors.white, // AR overlay:
              ),
            ),
          ],
        ),
        const SizedBox(height: Spacing.xl2),
        Text(
          ref.tr(
            t(
              pt: 'Toque num edificio para saber mais',
              en: 'Tap a building to learn more',
              es: 'Toque un edificio para saber mas',
            ),
          ),
          style: context.headlineMedium.copyWith(
            color: Colors.white, // AR overlay:
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
