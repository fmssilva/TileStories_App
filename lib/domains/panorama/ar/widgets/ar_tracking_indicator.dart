import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grande_panorama_ar/ar_core/models/ar_tracking_state.dart';
import 'package:grande_panorama_ar/ar_core/viewport/viewport_state.dart';
import 'package:grande_panorama_ar/ar_core/viewport/viewport_state_provider.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/utils/i18n/extensions/context_extensions.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';
import '../providers/panorama_ar_providers.dart';

/// Floating indicator showing the current AR tracking state.
///
/// ## Behaviour
/// - **Searching**: phone icon, "Point at the panel" text.
/// - **Initialising**: radar icon, "Detecting..." text.
/// - **Tracking**: check icon, "AR active" text — auto-hides after 3 seconds.
/// - **Self-hides** when [ViewportMode] is [ViewportMode.offline] — no
///   conditional logic needed in the parent widget.
///
/// Uses [AnimatedSwitcher] for smooth state transitions and
/// `Semantics(liveRegion: true)` so screen readers announce state changes.
class ARTrackingIndicator extends ConsumerStatefulWidget {
  const ARTrackingIndicator({super.key});

  @override
  ConsumerState<ARTrackingIndicator> createState() =>
      _ARTrackingIndicatorState();
}

class _ARTrackingIndicatorState extends ConsumerState<ARTrackingIndicator> {
  Timer? _hideTimer;
  bool _hidden = false;

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final trackingState = ref.watch(
      panoramaARControllerProvider.select((s) => s.trackingState),
    );
    final viewportMode = ref.watch(viewportStateProvider.select((s) => s.mode));

    // Self-hide in offline mode — the indicator is only meaningful in live AR.
    if (viewportMode == ViewportMode.offline) return const SizedBox.shrink();

    // Start / cancel auto-hide timer when tracking state is reached.
    ref.listen(panoramaARControllerProvider.select((s) => s.trackingState), (
      previous,
      next,
    ) {
      if (next == ARTrackingState.tracking) {
        _hidden = false;
        _hideTimer?.cancel();
        _hideTimer = Timer(const Duration(seconds: 3), () {
          if (mounted) setState(() => _hidden = true);
        });
      } else {
        _hideTimer?.cancel();
        if (_hidden) setState(() => _hidden = false);
      }
    });

    if (_hidden) return const SizedBox.shrink();

    final child = _buildChip(context, trackingState);

    return Semantics(
      liveRegion: true,
      child: AnimatedSwitcher(duration: AnimationTokens.medium, child: child),
    );
  }

  Widget _buildChip(BuildContext context, ARTrackingState state) {
    final (
      IconData icon,
      TranslatableString label,
      Color color,
    ) = switch (state) {
      ARTrackingState.searching => (
        Icons.search_rounded,
        t(
          pt: 'Aponte para o painel',
          en: 'Point at the panel',
          es: 'Apunte al panel',
        ),
        context.warning,
      ),
      ARTrackingState.initializing || ARTrackingState.limited => (
        Icons.radar_rounded,
        t(pt: 'A detetar...', en: 'Detecting...', es: 'Detectando...'),
        context.warning,
      ),
      ARTrackingState.tracking => (
        Icons.check_circle_outline_rounded,
        t(pt: 'AR activo', en: 'AR active', es: 'AR activo'),
        context.success,
      ),
      ARTrackingState.error => (
        Icons.error_outline_rounded,
        t(pt: 'Erro AR', en: 'AR error', es: 'Error AR'),
        context.error,
      ),
      _ => (
        Icons.info_outline_rounded,
        t(pt: 'AR', en: 'AR', es: 'AR'),
        context.onSurfaceVariant,
      ),
    };

    return Container(
      key: ValueKey(state),
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.md,
        vertical: Spacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        border: Border.all(color: color.withValues(alpha: 0.6)),
        borderRadius: RadiusTokens.radiusSm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: SizeTokens.iconSm, color: color),
          const SizedBox(width: Spacing.xs),
          Text(ref.tr(label), style: context.labelSmall.copyWith(color: color)),
        ],
      ),
    );
  }
}
