import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';
import 'package:grande_panorama_ar/utils/i18n/extensions/context_extensions.dart';
import '../providers/panorama_ar_providers.dart';

/// Shown in the AR live view when ARCore is not available on this device.
///
/// Displays a clear explanation and offers the user a CTA to switch to the
/// offline panorama viewer, which works on all devices.
///
/// Tapping the CTA calls [PanoramaARController.setLiveMode(false)], which
/// transitions the same [PanoramaARPage] to offline mode — no navigation
/// needed. The user can then explore the full panorama as an interactive map.
class ARNotAvailableWidget extends ConsumerWidget {
  const ARNotAvailableWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Icon ──────────────────────────────────────────────────────────
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: context.semanticColors.errorContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.view_in_ar_outlined,
                size: 44,
                color: context.error,
              ),
            ),

            const SizedBox(height: Spacing.xl),

            // ── Title ─────────────────────────────────────────────────────────
            Text(
              ref.tr(
                const TranslatableString(
                  pt: 'AR não disponível neste dispositivo',
                  en: 'AR not available on this device',
                  es: 'AR no disponible en este dispositivo',
                ),
              ),
              style: context.titleLarge.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: Spacing.md),

            // ── Explanation ───────────────────────────────────────────────────
            Text(
              ref.tr(
                const TranslatableString(
                  pt:
                      'Este dispositivo não é compatível com Google Play Services for AR (ARCore), '
                      'que é necessário para a experiência de realidade aumentada.',
                  en:
                      'This device is not compatible with Google Play Services for AR (ARCore), '
                      'which is required for the augmented reality experience.',
                  es:
                      'Este dispositivo no es compatible con Google Play Services for AR (ARCore), '
                      'que es necesario para la experiencia de realidad aumentada.',
                ),
              ),
              style: context.bodyMedium.copyWith(
                color: context.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: Spacing.lg),

            // ── Secondary explanation ─────────────────────────────────────────
            Text(
              ref.tr(
                const TranslatableString(
                  pt:
                      'Mas não se preocupe! Pode ainda explorar o panorama em modo offline, '
                      'navegando e descobrindo todos os pontos de interesse como num mapa interativo.',
                  en:
                      "Don't worry! You can still explore the panorama in offline mode, "
                      'navigating and discovering all points of interest like an interactive map.',
                  es:
                      '¡No se preocupe! Aún puede explorar el panorama en modo sin conexión, '
                      'navegando y descubriendo todos los puntos de interés como en un mapa interactivo.',
                ),
              ),
              style: context.bodySmall.copyWith(
                color: context.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: Spacing.xl3),

            // ── CTA button ────────────────────────────────────────────────────
            FilledButton.icon(
              onPressed: () {
                ref
                    .read(panoramaARControllerProvider.notifier)
                    .setLiveMode(false);
              },
              icon: const Icon(Icons.map_outlined),
              label: Text(
                ref.tr(
                  const TranslatableString(
                    pt: 'Explorar Panorama Offline',
                    en: 'Explore Offline Panorama',
                    es: 'Explorar Panorama Sin Conexión',
                  ),
                ),
              ),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.xl,
                  vertical: Spacing.md,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
