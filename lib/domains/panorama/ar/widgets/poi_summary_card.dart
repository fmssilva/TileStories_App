import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:grande_panorama_ar/components/ui/ui_components.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/utils/i18n/extensions/context_extensions.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';
import 'package:grande_panorama_ar/utils/prefs/prefs_keys.dart';
import '../../models/poi.dart';
import '../../providers/panorama_providers.dart';
import 'poi_action_buttons.dart';

/// Compact card shown near a tapped POI marker.
///
/// Exactly 280 dp wide. Animates in with scale 0.85→1.0 and fade 0→1
/// using [AnimationTokens.fast] + [AnimationTokens.luxurySpring].
///
/// ## Actions
/// - **Dismiss X**: clears both [selectedPOIProvider] and [poiDisplayModeProvider].
/// - **"Mais Info"**: promotes to [POIDisplayMode.sheet].
/// - **Bookmark**: toggles persist in [PrefsKeys.bookmarkedPOIIds].
/// - **Tap outside**: handled by parent [PanoramaARView] GestureDetector.
///
/// ## Architecture notes
/// - [poiDisplayModeProvider] owns the display tier (summary vs sheet vs none).
/// - [selectedPOIProvider] owns *which* POI is selected.
/// - Closing always clears BOTH providers.
class POISummaryCard extends ConsumerStatefulWidget {
  const POISummaryCard({required this.poi, super.key});

  final POI poi;

  @override
  ConsumerState<POISummaryCard> createState() => _POISummaryCardState();
}

class _POISummaryCardState extends ConsumerState<POISummaryCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;

  bool _bookmarked = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AnimationTokens.fast,
    );
    _scale = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: AnimationTokens.luxurySpring),
    );
    _opacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _controller.forward();
    _loadBookmark();
  }

  Future<void> _loadBookmark() async {
    final prefs = SharedPreferencesAsync();
    final raw = await prefs.getString(PrefsKeys.bookmarkedPOIIds);
    if (!mounted) return;
    final List<dynamic> ids = raw != null
        ? (jsonDecode(raw) as List<dynamic>)
        : [];
    setState(() => _bookmarked = ids.contains(widget.poi.id));
  }

  Future<void> _toggleBookmark() async {
    final prefs = SharedPreferencesAsync();
    final raw = await prefs.getString(PrefsKeys.bookmarkedPOIIds);
    final List<String> ids = raw != null
        ? (jsonDecode(raw) as List<dynamic>).cast<String>()
        : [];
    if (_bookmarked) {
      ids.remove(widget.poi.id);
    } else {
      ids.add(widget.poi.id);
    }
    await prefs.setString(PrefsKeys.bookmarkedPOIIds, jsonEncode(ids));
    if (mounted) setState(() => _bookmarked = !_bookmarked);
  }

  void _dismiss() {
    // Always clear BOTH providers on dismiss.
    ref.read(poiDisplayModeProvider.notifier).close();
    ref.read(selectedPOIProvider.notifier).selectPOI(null);
  }

  void _openDetail() {
    ref.read(poiDisplayModeProvider.notifier).open(POIDisplayMode.sheet);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final poi = widget.poi;
    final poiType = poi.poiTypeEnum;
    final categoryColor = poiType.accentColor;
    final categoryLabel = ref.tr(
      TranslatableString(
        pt: poiType.namePt,
        en: poiType.nameEn,
        es: poiType.nameEs,
      ),
    );
    final survivalIcon = _survivalIcon(poi.survivalStatus);
    final survivalColor = _survivalColor(context, poi.survivalStatus);
    final survivalLabel = _survivalLabel(ref, poi.survivalStatus);

    // Truncate description to 80 chars.
    final rawDesc = ref.tr(poi.description);
    final desc = rawDesc.length > 80
        ? '${rawDesc.substring(0, 80).trimRight()}...'
        : rawDesc;

    return FadeTransition(
      opacity: _opacity,
      child: ScaleTransition(
        scale: _scale,
        child: SizedBox(
          width: 280,
          child: Material(
            color: context.cardSurface,
            borderRadius: RadiusTokens.heroCardRadius,
            elevation: ElevationTokens.bottomSheet,
            child: Padding(
              padding: const EdgeInsets.all(Spacing.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header row: badges + dismiss X ──────────────────────
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Badges group — Wrap prevents overflow on long labels.
                      Expanded(
                        child: Wrap(
                          spacing: Spacing.xs,
                          runSpacing: Spacing.xs / 2,
                          children: [
                            InfoBadge(
                              label: categoryLabel,
                              color: categoryColor,
                            ),
                            InfoBadge(
                              label: survivalLabel,
                              color: survivalColor,
                              leadingIcon: survivalIcon,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: Spacing.xs),
                      // Bookmark button
                      Tooltip(
                        message: _bookmarked
                            ? ref.tr(
                                t(
                                  pt: 'Remover favorito',
                                  en: 'Remove bookmark',
                                  es: 'Eliminar marcador',
                                ),
                              )
                            : ref.tr(
                                t(
                                  pt: 'Guardar favorito',
                                  en: 'Bookmark',
                                  es: 'Guardar marcador',
                                ),
                              ),
                        child: Semantics(
                          button: true,
                          label: _bookmarked
                              ? ref.tr(
                                  t(
                                    pt: 'Remover favorito',
                                    en: 'Remove bookmark',
                                    es: 'Eliminar marcador',
                                  ),
                                )
                              : ref.tr(
                                  t(
                                    pt: 'Guardar favorito',
                                    en: 'Bookmark',
                                    es: 'Guardar marcador',
                                  ),
                                ),
                          child: GestureDetector(
                            key: const Key('poi_summary_bookmark'),
                            onTap: _toggleBookmark,
                            child: Padding(
                              padding: const EdgeInsets.all(Spacing.xs),
                              child: Icon(
                                _bookmarked
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: SizeTokens.iconSm,
                                color: _bookmarked
                                    ? context.error
                                    : context.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Dismiss X button
                      Tooltip(
                        message: ref.tr(
                          t(pt: 'Fechar', en: 'Close', es: 'Cerrar'),
                        ),
                        child: Semantics(
                          button: true,
                          label: ref.tr(
                            t(pt: 'Fechar', en: 'Close', es: 'Cerrar'),
                          ),
                          child: GestureDetector(
                            key: const Key('poi_summary_dismiss'),
                            onTap: _dismiss,
                            child: Padding(
                              padding: const EdgeInsets.all(Spacing.xs),
                              child: Icon(
                                Icons.close_rounded,
                                size: SizeTokens.iconSm,
                                color: context.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: Spacing.xs),

                  // ── POI name (titleMedium bold) ───────────────────────────
                  Text(
                    ref.tr(poi.name),
                    style: context.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: Spacing.xs),

                  // ── Description (80-char truncated) ──────────────────────
                  Text(
                    desc,
                    key: const Key('poi_summary_description'),
                    style: context.bodySmall.copyWith(
                      color: context.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: Spacing.sm),

                  // ── Action buttons row ───────────────────────────────────
                  POIActionButtons(poi: poi),

                  const SizedBox(height: Spacing.sm),

                  // ── "Mais Info" button ───────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const Key('poi_summary_mais_info'),
                      onPressed: _openDetail,
                      child: Text(
                        ref.tr(
                          t(
                            pt: 'Mais Info',
                            en: 'More Info',
                            es: 'Más Información',
                          ),
                        ),
                      ),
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

  // ── Survival-status helpers ─────────────────────────────────────────────────

  IconData _survivalIcon(String status) => switch (status) {
    'intact' => Icons.check_circle_outline_rounded,
    'damaged' => Icons.warning_amber_rounded,
    _ => Icons.cancel_outlined,
  };

  Color _survivalColor(BuildContext context, String status) => switch (status) {
    'intact' => context.success,
    'damaged' => context.warning,
    _ => context.error,
  };

  String _survivalLabel(WidgetRef ref, String status) => switch (status) {
    'intact' => ref.tr(t(pt: 'Intacto', en: 'Intact', es: 'Intacto')),
    'damaged' => ref.tr(t(pt: 'Danificado', en: 'Damaged', es: 'Danado')),
    _ => ref.tr(t(pt: 'Destruido', en: 'Destroyed', es: 'Destruido')),
  };
}
