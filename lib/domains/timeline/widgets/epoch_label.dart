import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/utils/i18n/extensions/context_extensions.dart';

import '../models/time_period.dart';
import '../providers/timeline_provider.dart';

/// Displays the name and subtitle of the currently active epoch.
///
/// Swaps content via [AnimatedSwitcher] with a unique key per epoch so the
/// widget is fully replaced (not updated in place), giving a clean cross-fade.
///
/// Accessibility:
///   - [Semantics.liveRegion] announces epoch changes to screen readers.
///   - Respects [MediaQuery.disableAnimations].
class EpochLabel extends ConsumerWidget {
  const EpochLabel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final epoch = ref.watch(timelineProvider);
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      liveRegion: true,
      child: AnimatedSwitcher(
        duration: disableAnim ? Duration.zero : AnimationTokens.medium,
        child: _EpochContent(key: ValueKey(epoch), epoch: epoch),
      ),
    );
  }
}

/// Inner widget that carries the [ValueKey] so [AnimatedSwitcher] replaces it
/// entirely when the epoch changes, rather than updating in place.
class _EpochContent extends ConsumerWidget {
  const _EpochContent({required this.epoch, super.key});

  final TimePeriod epoch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          ref.tr(epoch.label),
          style: context.titleMedium.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 2),
        Text(
          ref.tr(epoch.subtitle),
          style: context.bodySmall.copyWith(color: context.onSurfaceVariant),
        ),
      ],
    );
  }
}
