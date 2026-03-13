import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/utils/i18n/extensions/context_extensions.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';
import '../../models/poi.dart';

/// Action buttons displayed below a POI detail sheet.
///
/// Two actions (Phase 1):
///   • Share  — shares the POI name + description via [SharePlus.instance.share]
///   • Map    — disabled stub ("Ver no Mapa") — fully enabled in Phase 2
///
/// ## Usage
/// ```dart
/// POIActionButtons(poi: poi)
/// ```
///
/// No 3D button in Phase 1 because `kAR3DNodes = []`.
class POIActionButtons extends ConsumerWidget {
  const POIActionButtons({required this.poi, super.key});

  final POI poi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shareLabel = ref.tr(t(pt: 'Partilhar', en: 'Share', es: 'Compartir'));
    final mapLabel = ref.tr(
      t(pt: 'Ver no Mapa', en: 'View on Map', es: 'Ver en el Mapa'),
    );

    return Padding(
      padding: const EdgeInsets.only(top: Spacing.md),
      child: Row(
        children: [
          // ── Share button ────────────────────────────────────────────────
          Expanded(
            child: Semantics(
              button: true,
              label: shareLabel,
              child: OutlinedButton.icon(
                key: const Key('poi_action_share'),
                onPressed: () => _onShare(context, ref),
                icon: const Icon(Icons.share_outlined),
                label: Text(shareLabel),
              ),
            ),
          ),
          const SizedBox(width: Spacing.md),
          // ── Map stub — disabled in Phase 1 ─────────────────────────────
          Expanded(
            child: Semantics(
              button: true,
              label: mapLabel,
              child: Tooltip(
                // TODO(Phase2): remove tooltip when map is implemented
                message: ref.tr(
                  t(
                    pt: 'Disponivel em breve',
                    en: 'Coming soon',
                    es: 'Proximamente',
                  ),
                ),
                child: OutlinedButton.icon(
                  key: const Key('poi_action_map'),
                  // Disabled in Phase 1
                  onPressed: null,
                  icon: const Icon(Icons.map_outlined),
                  label: Text(mapLabel),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onShare(BuildContext context, WidgetRef ref) async {
    final name = ref.tr(poi.name);
    final description = ref.tr(poi.description);
    final text =
        '$name\n\n$description\n\n'
        // TODO(Phase2): replace with real domain
        'https://tilestories.app';

    await SharePlus.instance.share(ShareParams(text: text, subject: name));
  }
}
