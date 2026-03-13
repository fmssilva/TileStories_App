import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grande_panorama_ar/components/ui/ui_components.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/utils/i18n/extensions/context_extensions.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';
import 'package:grande_panorama_ar/domains/timeline/models/time_period.dart';
import 'package:grande_panorama_ar/domains/timeline/providers/timeline_provider.dart';
import '../../models/poi.dart';
import '../../providers/panorama_providers.dart';
import 'poi_action_buttons.dart';

/// Full-detail bottom sheet for a selected POI.
///
/// A [DraggableScrollableSheet] that shows the complete historical
/// description, category, and survival-status information for [poi].
/// Replaces the compact [POISummaryCard] when the user taps it.
///
/// Shown when [poiDisplayModeProvider] == [POIDisplayMode.sheet].
/// Closing this sheet sets [poiDisplayModeProvider] → [POIDisplayMode.none].
///
/// ## Scroll-to-expand behaviour
/// The sheet starts at 50% of screen height. Dragging UP expands it to 92%.
/// The two snap points (50% / 92%) make the gesture feel intentional.
/// When the content is shorter than the sheet, no scroll bar appears;
/// when taller, scrolling happens inside the expanded sheet.
///
/// ## Layout (top → bottom inside the sheet)
/// 1. Drag handle
/// 2. Header row: close button + POI name headline
/// 3. Epoch context strip — left-accented Container in the POI's type color;
///    [bodyMedium] weight 500; updates live on timeline change
/// 4. [SectionHeader] "Categoria"
///    └─ category badge row (TappableCard style)
/// 5. [SectionHeader] "Terramoto de 1755"
///    └─ survival status row with icon + translated label
/// 6. [SectionHeader] "Historia"
///    └─ full description body text
/// 7. "Então vs Agora" (conditional — intact + currentPhotoUrl only)
/// 8. Action buttons row
///
/// ## Usage
/// Rendered inside [PanoramaARView]'s Stack when the display mode is [sheet]:
/// ```dart
/// if (displayMode == POIDisplayMode.sheet && poi != null)
///   Positioned.fill(child: POIDetailSheet(poi: poi!))
/// ```
class POIDetailSheet extends ConsumerWidget {
  const POIDetailSheet({required this.poi, super.key});

  final POI poi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Semi-transparent scrim so the AR scene is still dimly visible.
    // Tapping the scrim closes the sheet.
    return GestureDetector(
      onTap: () => ref.read(poiDisplayModeProvider.notifier).close(),
      child: ColoredBox(
        color: Colors.black.withValues(
          alpha: 0.55,
        ), // AR overlay: scrim over live camera feed
        child: GestureDetector(
          // Swallow taps on the sheet itself so they don't close the scrim.
          onTap: () {},
          child: DraggableScrollableSheet(
            // Start at half screen; user can drag up to near-full-screen.
            initialChildSize: 0.55,
            minChildSize: 0.35,
            maxChildSize: 0.92,
            // expand:true lets the sheet fill its Stack parent so it can
            // grow upward correctly.  The scrim's Positioned.fill parent
            // provides the unbounded height.
            expand: true,
            // Two snap points give a satisfying "half" vs "full" feel.
            snap: true,
            snapSizes: const [0.55, 0.92],
            builder: (sheetContext, scrollController) {
              return ClipRRect(
                borderRadius: RadiusTokens.bottomSheetRadius,
                child: ColoredBox(
                  color: context.surface,
                  // Use a Consumer so the epoch context line re-watches
                  // timelineProvider independently of the sheet's own lifecycle.
                  // Without this, DraggableScrollableSheet caches the builder
                  // and the outer build's epoch variable becomes stale.
                  child: Consumer(
                    builder: (_, innerRef, __) {
                      final epoch = innerRef.watch(timelineProvider);
                      return SingleChildScrollView(
                        controller: scrollController,
                        padding: EdgeInsets.fromLTRB(
                          Spacing.xl2,
                          Spacing.sm,
                          Spacing.xl2,
                          Spacing.xl2 + MediaQuery.of(context).padding.bottom,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // ── Drag handle ─────────────────────────────────
                            Center(
                              child: Container(
                                key: const Key('poi_detail_drag_handle'),
                                width: 36,
                                height: 4,
                                margin: const EdgeInsets.only(
                                  bottom: Spacing.md,
                                ),
                                decoration: BoxDecoration(
                                  color: context.outline,
                                  borderRadius: RadiusTokens.radiusFull,
                                ),
                              ),
                            ),

                            // ── Header: title + close button ─────────────────
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    ref.tr(poi.name),
                                    style: context.headlineSmall.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: Spacing.sm),
                                Semantics(
                                  button: true,
                                  label: ref.tr(
                                    t(
                                      pt: 'Fechar detalhes',
                                      en: 'Close details',
                                      es: 'Cerrar detalles',
                                    ),
                                  ),
                                  child: IconButton(
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      key: Key('poi_detail_close_button'),
                                    ),
                                    iconSize: SizeTokens.iconMd,
                                    color: context.onSurfaceVariant,
                                    tooltip: ref.tr(
                                      t(
                                        pt: 'Fechar',
                                        en: 'Close',
                                        es: 'Cerrar',
                                      ),
                                    ),
                                    onPressed: () => ref
                                        .read(poiDisplayModeProvider.notifier)
                                        .close(),
                                  ),
                                ),
                              ],
                            ),

                            // ── Epoch context line ────────────────────────────
                            // Promoted from bodySmall italic to a left-accented
                            // strip so it reads clearly at a glance. The 2dp
                            // border uses the POI's type accent color for visual
                            // continuity with the marker the user just tapped.
                            Container(
                              key: const Key('poi_detail_epoch_context'),
                              margin: const EdgeInsets.symmetric(
                                vertical: Spacing.xs,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: Spacing.sm,
                                vertical: Spacing.xs,
                              ),
                              decoration: BoxDecoration(
                                // Subtle tint from the type accent color.
                                color: poi.poiTypeEnum.accentColor.withValues(
                                  alpha: 0.07,
                                ),
                                borderRadius: RadiusTokens.radiusSm,
                                border: Border(
                                  left: BorderSide(
                                    color: poi.poiTypeEnum.accentColor,
                                    width: 2.5,
                                  ),
                                ),
                              ),
                              child: Text(
                                ref.tr(
                                  _epochContextMessage(
                                    epoch,
                                    poi.survivalStatus,
                                  ),
                                ),
                                style: context.bodyMedium.copyWith(
                                  color: context.onSurface,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),

                            // ── Section: Categoria ───────────────────────────
                            SectionHeader(
                              title: t(
                                pt: 'Categoria',
                                en: 'Category',
                                es: 'Categoria',
                              ),
                            ),
                            _CategoryRow(poi: poi),

                            // ── Section: Terramoto de 1755 ───────────────────
                            SectionHeader(
                              title: t(
                                pt: 'Terramoto de 1755',
                                en: 'Earthquake of 1755',
                                es: 'Terremoto de 1755',
                              ),
                            ),
                            _SurvivalRow(survivalStatus: poi.survivalStatus),

                            // ── Section: Historia ────────────────────────────
                            SectionHeader(
                              title: t(
                                pt: 'Historia',
                                en: 'History',
                                es: 'Historia',
                              ),
                            ),
                            const SizedBox(height: Spacing.xs),
                            Text(
                              ref.tr(poi.description),
                              style: context.bodyLarge.copyWith(
                                color: context.onSurface,
                                height: 1.55,
                              ),
                            ),

                            // ── "Então vs Agora" (Then vs Now) ───────────────
                            // Only shown when the building survived intact AND
                            // a current photograph URL is available.
                            if (poi.survivalStatus == 'intact' &&
                                poi.currentPhotoUrl != null)
                              _ThenVsNowRow(
                                key: const Key('poi_detail_then_vs_now'),
                                currentPhotoUrl: poi.currentPhotoUrl!,
                              ),

                            // ── Action buttons ───────────────────────────────
                            POIActionButtons(poi: poi),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Returns the epoch-context message that combines [epoch] × [survivalStatus].
  ///
  /// 8 valid combinations:
  /// - pre1755 + any          → "Este edifício existia antes de 1755"
  /// - earthquake + destroyed → "Destruído no terramoto de 1755"
  /// - earthquake + damaged   → "Danificado no terramoto de 1755"
  /// - earthquake + intact    → "Sobreviveu ao terramoto de 1755"
  /// - pombalina + intact     → "Este edifício existe hoje"
  /// - pombalina + damaged    → "Este edifício foi restaurado"
  /// - pombalina + destroyed  → "Destruído — não reconstruído na era pombalina"
  /// - today + any intact/damaged → same as pombalina equivalents
  TranslatableString _epochContextMessage(
    TimePeriod epoch,
    String survivalStatus,
  ) {
    if (epoch == TimePeriod.pre1755) {
      return t(
        pt: 'Este edifício existia antes de 1755',
        en: 'This building existed before 1755',
        es: 'Este edificio existía antes de 1755',
      );
    }
    if (epoch == TimePeriod.earthquake) {
      return switch (survivalStatus) {
        'destroyed' => t(
          pt: 'Destruído no terramoto de 1755',
          en: 'Destroyed in the 1755 earthquake',
          es: 'Destruido en el terremoto de 1755',
        ),
        'damaged' => t(
          pt: 'Danificado no terramoto de 1755',
          en: 'Damaged in the 1755 earthquake',
          es: 'Dañado en el terremoto de 1755',
        ),
        _ => t(
          pt: 'Sobreviveu ao terramoto de 1755',
          en: 'Survived the 1755 earthquake',
          es: 'Sobrevivió al terremoto de 1755',
        ),
      };
    }
    // pombalina or today
    return switch (survivalStatus) {
      'destroyed' => t(
        pt: 'Destruído — não reconstruído',
        en: 'Destroyed — not rebuilt',
        es: 'Destruido — no reconstruido',
      ),
      'damaged' => t(
        pt: 'Este edifício foi restaurado',
        en: 'This building was restored',
        es: 'Este edificio fue restaurado',
      ),
      _ => t(
        pt: 'Este edifício existe hoje',
        en: 'This building exists today',
        es: 'Este edificio existe hoy',
      ),
    };
  }
}

// =============================================================================
// Private sub-widgets
// =============================================================================

/// Displays a category chip row using the POI's 8-type enum.
/// Replaces the legacy 4-value string switch — all 8 types now get the
/// correct accent colour and translated name.
class _CategoryRow extends ConsumerWidget {
  const _CategoryRow({required this.poi});

  final POI poi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final type = poi.poiTypeEnum;
    final color = type.accentColor;
    final label = ref.tr(
      TranslatableString(pt: type.namePt, en: type.nameEn, es: type.nameEs),
    );

    return TappableCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: Spacing.sm,
        ),
        child: Row(
          children: [
            Icon(type.iconData, size: SizeTokens.iconSm, color: color),
            const SizedBox(width: Spacing.sm),
            Text(
              label,
              style: context.bodyMedium.copyWith(
                color: context.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Displays a survival-status row for the given [survivalStatus] string.
class _SurvivalRow extends ConsumerWidget {
  const _SurvivalRow({required this.survivalStatus});

  final String survivalStatus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final icon = _icon(survivalStatus);
    final color = _color(context, survivalStatus);
    final label = _label(ref, survivalStatus);

    return TappableCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: Spacing.sm,
        ),
        child: Row(
          children: [
            Icon(icon, size: SizeTokens.iconSm, color: color),
            const SizedBox(width: Spacing.sm),
            Text(
              label,
              style: context.bodyMedium.copyWith(
                color: context.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _icon(String status) => switch (status) {
    'intact' => Icons.check_circle_outline_rounded,
    'damaged' => Icons.warning_amber_rounded,
    _ => Icons.cancel_outlined,
  };

  Color _color(BuildContext context, String status) => switch (status) {
    'intact' => context.success,
    'damaged' => context.warning,
    _ => context.error,
  };

  String _label(WidgetRef ref, String status) => switch (status) {
    'intact' => ref.tr(
      t(
        pt: 'Sobreviveu intacto ao terramoto de 1755',
        en: 'Survived the 1755 earthquake intact',
        es: 'Sobrevivio intacto al terremoto de 1755',
      ),
    ),
    'damaged' => ref.tr(
      t(
        pt: 'Danificado — reconstruido posteriormente',
        en: 'Damaged — later rebuilt',
        es: 'Danado — reconstruido posteriormente',
      ),
    ),
    _ => ref.tr(
      t(
        pt: 'Destruido pelo terramoto de 1755',
        en: 'Destroyed by the 1755 earthquake',
        es: 'Destruido por el terremoto de 1755',
      ),
    ),
  };
}

/// "Então vs Agora" comparison row.
///
/// Shows two side-by-side panels:
///   Left  — historical painting crop placeholder
///   Right — current photograph from [currentPhotoUrl]
///
/// Only rendered when [poi.survivalStatus == 'intact'] AND
/// [poi.currentPhotoUrl] is non-null.  Absent for destroyed buildings or
/// when no current photo has been catalogued.
class _ThenVsNowRow extends ConsumerWidget {
  const _ThenVsNowRow({required this.currentPhotoUrl, super.key});

  final String currentPhotoUrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: Spacing.sm),
        SectionHeader(
          title: t(
            pt: 'Então vs Agora',
            en: 'Then vs Now',
            es: 'Entonces vs Ahora',
          ),
        ),
        const SizedBox(height: Spacing.xs),
        Row(
          children: [
            // ── "Então" (historical painting placeholder) ────────────────
            Expanded(
              child: ClipRRect(
                borderRadius: RadiusTokens.radiusMd,
                child: Container(
                  height: 120,
                  color: context.onSurface.withValues(alpha: 0.08),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.image_outlined,
                        size: SizeTokens.iconLg,
                        color: context.onSurfaceVariant,
                      ),
                      const SizedBox(height: Spacing.xs),
                      Text(
                        ref.tr(t(pt: 'Então', en: 'Then', es: 'Entonces')),
                        style: context.labelSmall.copyWith(
                          color: context.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: Spacing.sm),
            // ── "Agora" (current photo from URL) ─────────────────────────
            Expanded(
              child: ClipRRect(
                borderRadius: RadiusTokens.radiusMd,
                child: Container(
                  height: 120,
                  color: context.onSurface.withValues(alpha: 0.08),
                  child: currentPhotoUrl.isNotEmpty
                      ? Image.network(
                          currentPhotoUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              _photoPlaceholder(context, ref),
                        )
                      : _photoPlaceholder(context, ref),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _photoPlaceholder(BuildContext context, WidgetRef ref) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.image_not_supported_outlined,
          size: SizeTokens.iconLg,
          color: context.onSurfaceVariant,
        ),
        const SizedBox(height: Spacing.xs),
        Text(
          ref.tr(t(pt: 'Agora', en: 'Now', es: 'Ahora')),
          style: context.labelSmall.copyWith(color: context.onSurfaceVariant),
        ),
      ],
    );
  }
}
