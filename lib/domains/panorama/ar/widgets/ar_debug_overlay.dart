import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import '../providers/panorama_ar_providers.dart';

/// Debug overlay for AR diagnostics — rendered ONLY when [kShowARDebugOverlay]
/// is `true` (compile-time constant via `--dart-define=SHOW_AR_DEBUG=true`).
///
/// Tree-shaken entirely in release builds thanks to the `if (kShowARDebugOverlay)`
/// guard in the parent [Stack].
///
/// Shows:
/// - Tracking state
/// - Tracking method (FULL_TRACKING / LAST_KNOWN_POSE)
/// - Current mode (Live / Offline)
/// - Active anchor presence
/// - Visible POI count (from renderSpecs)
class ARDebugOverlay extends ConsumerWidget {
  const ARDebugOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final arState = ref.watch(panoramaARControllerProvider);

    return Container(
      padding: const EdgeInsets.all(Spacing.sm),
      decoration: BoxDecoration(
        // AR overlay — black semi-transparent (permitted as AR overlay).
        color: Colors.black.withValues(alpha: 0.72), // AR overlay:
        borderRadius: RadiusTokens.radiusSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _row(context, 'KSHOW_AR_DEBUG', 'TRUE'),
          _row(context, 'MODE', arState.isLiveMode ? 'LIVE' : 'OFFLINE'),
          _row(context, 'TRACKING', arState.trackingState.name.toUpperCase()),
          _row(
            context,
            'METHOD',
            arState.currentAnchor != null ? 'FULL_TRACKING' : 'LAST_KNOWN_POSE',
          ),
          _row(
            context,
            'ANCHOR',
            arState.currentAnchor != null
                ? arState.currentAnchor!.imageId
                : 'none',
          ),
          _row(context, 'RENDER_SPECS', '${arState.renderSpecs.length}'),
          _row(context, 'ALL_POIS', '${arState.allPOIs.length}'),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 10,
              color: Colors.white70, // AR overlay:
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.white, // AR overlay:
            ),
          ),
        ],
      ),
    );
  }
}
