import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/utils/i18n/extensions/context_extensions.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';

import '../models/time_period.dart';
import '../providers/timeline_provider.dart';

/// Horizontal 4-stop segmented button for switching between historical epochs.
///
/// Uses Material 3 [SegmentedButton] — no extra dependency.
///
/// Narrow screen handling: screens < 400dp logical width show only the epoch
/// name per segment (no year subtitle), to avoid cramped tap targets.
///
/// Accessibility:
///   - Outer [Semantics] labels the group as a timeline control.
///   - Each segment emits [Semantics.selected] so screen readers announce state.
///   - Tap target height is [SizeTokens.tapTarget] (48px).
///   - Respects [MediaQuery.disableAnimations] for segment transitions.
class TimelineSlider extends ConsumerWidget {
  const TimelineSlider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(timelineProvider);
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      label: ref.tr(
        t(
          pt: 'Linha do tempo historica',
          en: 'Historical timeline',
          es: 'Linea del tempo historica',
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Use the widget's actual available width (not screen width) so
          // that the narrow mode activates correctly even when the slider
          // is embedded in a constrained layout (e.g. padded Positioned).
          // Threshold: 400dp — below this only epoch names are shown.
          final narrow = constraints.maxWidth < 400;

          return AnimatedSwitcher(
            duration: disableAnim ? Duration.zero : AnimationTokens.medium,
            child: SegmentedButton<TimePeriod>(
              key: ValueKey(
                current,
              ), // ensures AnimatedSwitcher replaces correctly
              style: ButtonStyle(
                // Active segment: primary (Gold). Inactive: surface.
                backgroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return context.primary;
                  }
                  return context.surface;
                }),
                foregroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return context.onPrimary;
                  }
                  return context.onSurface;
                }),
                minimumSize: WidgetStatePropertyAll(
                  Size(0, SizeTokens.tapTarget),
                ),
              ),
              segments: TimePeriod.values.map((period) {
                final label = ref.tr(period.label);
                return ButtonSegment<TimePeriod>(
                  value: period,
                  label: Semantics(
                    selected: period == current,
                    label: '$label ${period.year}',
                    child: narrow
                        ? Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                '${period.year}',
                                style: context.labelSmall.copyWith(
                                  color: period == current
                                      ? context.onPrimary.withValues(alpha: 0.7)
                                      : context.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                  ),
                );
              }).toList(),
              selected: {current},
              multiSelectionEnabled: false,
              onSelectionChanged: (selected) {
                if (selected.isNotEmpty) {
                  ref.read(timelineProvider.notifier).setEpoch(selected.first);
                }
              },
            ),
          );
        },
      ),
    );
  }
}
