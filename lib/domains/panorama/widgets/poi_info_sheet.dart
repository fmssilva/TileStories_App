import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/poi.dart';
import '../../../i18n/extensions/context_extensions.dart';
import '../../../i18n/models/translatable_string.dart';
import '../../../design/design_system.dart';

/// @index-widget panorama-info-sheet
/// @layer domains/panorama
/// @description Bottom sheet displaying POI details (name, description, category, 1755 status, action buttons)
/// @ui-type ConsumerWidget (Modal bottom sheet with drag handle)
/// @visual-logic Displays translated content, color-coded survival badge (green/red), category icon, 3 action buttons
/// @translations Uses ref.tr() for POI name/description + inline t() for UI strings
/// @interactions Drag to dismiss, "More Info"/"View on Map"/"Share" buttons (TODO implementations)
/// @depends-on domains/panorama/models/poi, core/i18n/extensions/context_extensions, core/i18n/models/translatable_string
/// @domain-usage Shown when user taps POIMarker, triggered by selectedPOIProvider state change
///
/// Bottom sheet displaying building details when user taps a POI marker
/// ConsumerWidget allows access to ref.tr() for inline translations
class POIInfoSheet extends ConsumerWidget {
  final POI poi;

  const POIInfoSheet({super.key, required this.poi});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(Spacing.xl2),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(Spacing.xl),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((255 * 0.1).round()),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle - visual affordance for dismissing sheet
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: Spacing.xl),
              decoration: BoxDecoration(
                color: context.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header with category icon and building name
          Row(
            children: [
              Text(
                _getCategoryIcon(poi.category),
                style: const TextStyle(fontSize: 32),
              ),
              const SizedBox(width: Spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Building name translated to current language
                    Text(
                      ref.tr(poi.name),
                      style: context.headlineSmall.copyWith(
                        fontWeight: FontWeight.bold,
                        color: context.onSurface,
                      ),
                    ),
                    // Translate building type (Power, Religious, etc.)
                    Text(
                      ref.tr(_getCategoryLabel(poi.category)),
                      style: context.bodyMedium.copyWith(
                        color: context.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: Spacing.lg),

          // Badge showing if building survived 1755 earthquake
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.md,
              vertical: Spacing.xs,
            ),
            decoration: BoxDecoration(
              color: poi.survived1755
                  ? context.success.withAlpha((255 * 0.1).round())
                  : context.error.withAlpha((255 * 0.1).round()),
              borderRadius: BorderRadius.circular(Spacing.xl),
              border: Border.all(
                color: poi.survived1755 ? context.success : context.error,
                width: 1.5,
              ),
            ),
            child: Text(
              // Inline translation for survival/destruction message
              poi.survived1755
                  ? ref.tr(
                      t(
                        pt: '✓ Sobreviveu ao Terramoto 1755',
                        en: '✓ Survived 1755 Earthquake',
                      ),
                    )
                  : ref.tr(
                      t(
                        pt: '✕ Destruído no Terramoto 1755',
                        en: '✕ Destroyed in 1755 Earthquake',
                      ),
                    ),
              style: context.labelMedium.copyWith(
                color: poi.survived1755 ? context.success : context.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: Spacing.lg),

          // Building description translated to current language
          Text(
            ref.tr(poi.description),
            style: context.bodyLarge.copyWith(color: context.onSurface),
          ),

          const SizedBox(height: Spacing.xl2),

          // Action buttons with translated labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ActionButton(
                icon: Icons.info_outline,
                label: ref.tr(t(pt: 'Mais Info', en: 'More Info')),
                onTap: () {
                  // TODO: Navigate to detailed building page
                },
              ),
              _ActionButton(
                icon: Icons.map_outlined,
                label: ref.tr(t(pt: 'Ver no Mapa', en: 'View on Map')),
                onTap: () {
                  // TODO: Open Google Maps
                },
              ),
              _ActionButton(
                icon: Icons.share_outlined,
                label: ref.tr(t(pt: 'Partilhar', en: 'Share')),
                onTap: () {
                  // TODO: Share functionality
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Returns emoji icon based on building category
  String _getCategoryIcon(String category) {
    switch (category) {
      case 'power':
        return '👑';
      case 'religious':
        return '⛪';
      case 'civil':
        return '🏛️';
      case 'maritime':
        return '⚓';
      default:
        return '📍';
    }
  }

  // Returns translated category label
  TranslatableString _getCategoryLabel(String category) {
    switch (category) {
      case 'power':
        return t(pt: 'Poder', en: 'Power');
      case 'religious':
        return t(pt: 'Religioso', en: 'Religious');
      case 'civil':
        return t(pt: 'Civil', en: 'Civil');
      case 'maritime':
        return t(pt: 'Marítimo', en: 'Maritime');
      default:
        return t(pt: 'Ponto de Interesse', en: 'Point of Interest');
    }
  }
}

/// Reusable action button widget (not a ConsumerWidget since it doesn't need translations)
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Spacing.md),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.md),
        child: Column(
          children: [
            Icon(icon, size: 28, color: context.primary),
            const SizedBox(height: Spacing.xs),
            Text(
              label,
              style: context.labelSmall.copyWith(
                color: context.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
