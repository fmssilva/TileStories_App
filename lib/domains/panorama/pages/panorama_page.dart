import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/panorama_providers.dart';
import '../widgets/panorama_with_pois.dart';
import '../widgets/poi_info_sheet.dart';
import '../models/poi.dart';
import '../../../i18n/extensions/context_extensions.dart';
import '../../../i18n/models/translatable_string.dart';
import '../../../i18n/widgets/language_switcher.dart';
import '../../../design/design_system.dart';
import '../../../components/feedback/async_value_builder.dart';
import '../../../layout/layout_manager.dart';
import '../../../layout/layout_slots.dart';

/// @index-page panorama-main
/// @layer domains/panorama
/// @description Main app page with panorama viewer, POI markers, legend, stats, and info dialog
/// @ui-type ConsumerWidget using LayoutManager with custom configuration
/// @app-structure Custom AppBar with controls + AsyncValue body + overlays (legend, stats)
/// @state Watches poisProvider (AsyncValue\<List\<POI\>\>), showPOIsProvider (bool)
/// @interactions POI tap -> bottom sheet, visibility toggle, info dialog, retry button on error
/// @translations All UI strings use ref.tr() + inline t() for PT/EN
/// @depends-on layout_manager, layout_slots, panorama_providers, PanoramaWithPOIs
/// @domain-usage Entry point for panorama domain with immersive layout
///
/// Main page displaying interactive panorama with POI markers
/// ConsumerWidget to access Riverpod providers and translations
///
/// LAYOUT SYSTEM:
/// - Uses LayoutManager with custom LayoutSlots
/// - Immersive preset: no safe area, scrollable disabled
/// - Custom AppBar with panorama-specific controls
class PanoramaPage extends ConsumerWidget {
  const PanoramaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint(
      '🎨 PanoramaPage: BUILDING PANORAMA PAGE - This should NOT appear on app start!',
    );

    final poisAsync = ref.watch(poisProvider);
    final showPOIs = ref.watch(showPOIsProvider);

    debugPrint('🎨 PanoramaPage: showPOIs = $showPOIs');
    debugPrint(
      '🎨 PanoramaPage: poisAsync state = ${poisAsync.hasValue
          ? "data"
          : poisAsync.isLoading
          ? "loading"
          : "error"}',
    );

    // Configure layout with custom AppBar and immersive body
    return LayoutManager(
      slots: LayoutSlots(
        header: _buildAppBar(context, ref, showPOIs),
        body: _buildBody(context, ref, poisAsync, showPOIs),
        scrollable: false, // Panorama handles its own panning
        safeArea: false, // Immersive full-screen experience
      ),
    );
  }

  /// Build custom AppBar with panorama controls
  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    WidgetRef ref,
    bool showPOIs,
  ) {
    return AppBar(
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // TileStories logo
          Image.asset(
            'assets/branding/Logo.png',
            height: 32,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 12),
          // App title
          Flexible(
            child: Text(
              ref.tr(
                t(
                  pt: 'Grande Panorama de Lisboa',
                  en: 'Great Panorama of Lisbon',
                ),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      actions: [
        // Language switcher dropdown
        const LanguageSwitcher(),
        // Theme switcher (light/dark/auto)
        const ThemeSwitcher(),
        // Toggle POIs visibility
        IconButton(
          icon: Icon(showPOIs ? Icons.visibility : Icons.visibility_off),
          onPressed: () {
            debugPrint('🎨 PanoramaPage: Toggling POI visibility');
            ref.read(showPOIsProvider.notifier).toggle();
          },
          tooltip: showPOIs
              ? ref.tr(t(pt: 'Ocultar Pontos', en: 'Hide Points'))
              : ref.tr(t(pt: 'Mostrar Pontos', en: 'Show Points')),
        ),
        // Info button
        IconButton(
          icon: const Icon(Icons.info_outline),
          onPressed: () => _showInfo(context, ref),
          tooltip: ref.tr(t(pt: 'Informação', en: 'Information')),
        ),
      ],
    );
  }

  /// Build the page body with async handling
  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<POI>> poisAsync,
    bool showPOIs,
  ) {
    // Async state handling for POIs loading with AsyncValueBuilder
    return AsyncValueBuilder<List<POI>>(
      value: poisAsync,
      loadingMessage: ref.tr(
        t(
          pt: 'A carregar pontos de interesse...',
          en: 'Loading points of interest...',
        ),
      ),
      errorMessage: (error) => ref.tr(
        t(pt: 'Erro ao carregar: $error', en: 'Loading error: $error'),
      ),
      onRetry: () {
        debugPrint('🔄 PanoramaPage: Retrying to load POIs');
        ref.invalidate(poisProvider);
      },
      retryText: ref.tr(t(pt: 'Tentar novamente', en: 'Try again')),
      data: (pois) {
        debugPrint('🎨 PanoramaPage: Rendering ${pois.length} POIs');
        return _buildPanoramaView(context, ref, pois, showPOIs);
      },
    );
  }

  Widget _buildPanoramaView(
    BuildContext context,
    WidgetRef ref,
    List<POI> pois,
    bool showPOIs,
  ) {
    return Stack(
      children: [
        PanoramaWithPOIs(
          pois: pois,
          showPOIs: showPOIs,
          onPOITap: (poi) => _showPOIInfo(context, ref, poi),
        ),
        if (showPOIs) _buildLegend(context, ref),
        _buildStats(context, ref, pois),
      ],
    );
  }

  /// Legend showing color coding for earthquake survival
  Widget _buildLegend(BuildContext context, WidgetRef ref) {
    return Positioned(
      top: Spacing.lg,
      right: Spacing.lg,
      child: Container(
        padding: const EdgeInsets.all(Spacing.md),
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(Spacing.md),
          border: Border.all(
            color: context.outline.withAlpha((255 * 0.3).round()),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha((255 * 0.15).round()),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              ref.tr(t(pt: 'Legenda', en: 'Legend')),
              style: context.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: context.onSurface,
              ),
            ),
            const SizedBox(height: Spacing.sm),
            _LegendItem(
              color: context.success,
              label: ref.tr(t(pt: 'Sobreviveu 1755', en: 'Survived 1755')),
            ),
            _LegendItem(
              color: context.error,
              label: ref.tr(t(pt: 'Destruído 1755', en: 'Destroyed 1755')),
            ),
          ],
        ),
      ),
    );
  }

  /// Stats showing total POIs and survival/destruction counts
  Widget _buildStats(BuildContext context, WidgetRef ref, List<POI> pois) {
    final survived = pois.where((p) => p.survived1755).length;
    final destroyed = pois.length - survived;

    return Positioned(
      bottom: Spacing.lg,
      left: Spacing.lg,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Spacing.lg,
          vertical: Spacing.md,
        ),
        decoration: BoxDecoration(
          color: context.primary.withAlpha((255 * 0.95).round()),
          borderRadius: BorderRadius.circular(Spacing.xl),
          border: Border.all(
            color: context.secondary.withAlpha((255 * 0.3).round()),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha((255 * 0.2).round()),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.location_on, color: context.onPrimary, size: 20),
            const SizedBox(width: Spacing.sm),
            Text(
              '${pois.length} POIs • ✓ $survived • ✕ $destroyed',
              style: context.labelLarge.copyWith(
                color: context.onPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Shows POI detail bottom sheet and updates selected POI state
  void _showPOIInfo(BuildContext context, WidgetRef ref, POI poi) {
    // Set selected POI in global state
    ref.read(selectedPOIProvider.notifier).selectPOI(poi);

    // Show modal bottom sheet with POI details
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => POIInfoSheet(poi: poi),
    );
  }

  /// Shows info dialog about the panorama and app instructions
  void _showInfo(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          ref.tr(
            t(pt: 'Grande Panorama de Lisboa', en: 'Great Panorama of Lisbon'),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ref.tr(
                t(
                  pt: 'Vista de Lisboa antes do terramoto de 1755',
                  en: 'View of Lisbon before the 1755 earthquake',
                ),
              ),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              ref.tr(
                t(
                  pt: 'Pintado por Gabriel del Barco (1700-1755)',
                  en: 'Painted by Gabriel del Barco (1700-1755)',
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              ref.tr(t(pt: 'Instruções:', en: 'Instructions:')),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              ref.tr(
                t(
                  pt: '• Arraste para explorar o panorama',
                  en: '• Drag to explore the panorama',
                ),
              ),
            ),
            Text(ref.tr(t(pt: '• Pinça para dar zoom', en: '• Pinch to zoom'))),
            Text(
              ref.tr(
                t(
                  pt: '• Toque nos marcadores para ver informação',
                  en: '• Tap markers to see information',
                ),
              ),
            ),
            Text(
              ref.tr(
                t(
                  pt: '• Verde: Sobreviveu ao terramoto',
                  en: '• Green: Survived the earthquake',
                ),
              ),
            ),
            Text(
              ref.tr(
                t(
                  pt: '• Vermelho: Destruído em 1755',
                  en: '• Red: Destroyed in 1755',
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

/// Simple legend item showing colored circle and label
class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
