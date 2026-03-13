import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../ar_core/models/ar_availability.dart';
import '../../../design/design_system.dart';
import '../../../utils/i18n/extensions/context_extensions.dart';
import '../../../utils/i18n/models/translatable_string.dart';
import '../../../utils/i18n/widgets/language_switcher.dart';
import '../../../layout/layout_manager.dart';
import '../../../layout/layout_slots.dart';
import '../../../layout/platform_info.dart';
import '../../../layout/widgets/footer_app.dart';
import '../../../layout/widgets/header.dart';
import '../../../navigation/histConfig/is_navigating_provider.dart';
import '../providers/camera_permission_provider.dart';
import '../../panorama/ar/providers/ar_infrastructure_providers.dart'
    show arAvailabilityProvider;

/// @index-page home
/// @layer domains/home
/// @description Luxury welcome page: MicroLabel greeting, Hero AR CTA card,
///              GoldDivider, Recent Discoveries section, LuxuryCard list items.
/// @ui-type ConsumerStatefulWidget â€” press state + Riverpod i18n
/// @app-structure LuxuryScaffold inside LayoutManager defaultPageBrowser preset
/// @interactions Hero card taps to /panorama; Avatar taps to /profile
/// @translations All user-facing text uses ref.tr() + t()
/// @animations RevealAnimation staggered r1â€“r5; press AnimatedScale 0.98
/// @depends-on LuxuryScaffold, LuxuryCard, GoldDivider, RevealAnimation, GoldAccentLine
/// @domain-usage Landing page â€” first impression, must delight
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  bool _heroPressed = false;
  bool _arCtaLoading = false;

  @override
  Widget build(BuildContext context) {
    final luxuryBody = LuxuryScaffold(child: _buildContent(context));
    return LayoutManager(
      slots: PlatformInfo.isApp(context)
          ? LayoutSlots(
              body: luxuryBody,
              footer: const FooterApp(),
              scrollable: false,
            )
          : LayoutSlots(
              header: const Header(),
              body: luxuryBody,
              scrollable: false,
            ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: Spacing.headerPaddingH,
        vertical: Spacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // â”€â”€ Header row â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          RevealAnimation(
            delay: AnimationTokens.r1,
            child: _buildHeaderRow(context),
          ),

          SizedBox(height: Spacing.sectionGap + 8),

          // â”€â”€ Hero AR CTA card â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          RevealAnimation(
            delay: AnimationTokens.r2,
            child: _buildHeroCard(context),
          ),

          const SizedBox(height: Spacing.lg),

          // Phase 1 CTAs: Explorar com AR / Explorar sem AR
          RevealAnimation(
            delay: AnimationTokens.r2,
            child: _buildCTAButtons(context),
          ),

          const SizedBox(height: Spacing.lg),

          // â”€â”€ Gold divider + section header â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          RevealAnimation(
            delay: AnimationTokens.r3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const GoldDivider(),
                const SizedBox(height: Spacing.sm),
                _buildSectionHeader(context),
              ],
            ),
          ),

          SizedBox(height: Spacing.sectionGap),

          // â”€â”€ Discovery cards â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
          RevealAnimation(
            delay: AnimationTokens.r4,
            child: _buildDiscoveryCard(
              context,
              icon: Icons.map_outlined,
              title: t(pt: 'Panorama Interativo', en: 'Interactive Panorama'),
              subtitle: t(
                pt: 'Explore Lisboa com AR',
                en: 'Explore Lisbon with AR',
              ),
              onTap: () {
                ref.read(isNavigatingProvider.notifier).set(true);
                context.go('/panorama');
              },
            ),
          ),

          const SizedBox(height: Spacing.sm),

          RevealAnimation(
            delay: AnimationTokens.r5,
            child: _buildDiscoveryCard(
              context,
              icon: Icons.history_edu_outlined,
              title: t(pt: 'História Viva', en: 'Living History'),
              subtitle: t(
                pt: 'Monumentos e azulejos de Lisboa',
                en: 'Lisbon monuments and azulejo tiles',
              ),
              onTap: () {},
            ),
          ),

          const SizedBox(height: Spacing.xl2),
        ],
      ),
    );
  }

  // â”€â”€ Header row â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _buildHeaderRow(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left: micro-label + greeting
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ref.tr(t(pt: 'BOA TARDE', en: 'GOOD AFTERNOON')),
                style: context.dmMicroLabel.copyWith(
                  color: context.microLabelColor,
                ),
              ),
              const SizedBox(height: 4),
              RichText(
                text: TextSpan(
                  style: DefaultTextStyle.of(context).style,
                  children: [
                    TextSpan(
                      text: ref.tr(t(pt: 'Explore ', en: 'Explore ')),
                      style: context.headlineLarge.copyWith(
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    TextSpan(
                      text: ref.tr(t(pt: 'História', en: 'History')),
                      style: context.frauncesItalic.copyWith(
                        fontSize: 28,
                        color: context.gold,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                ref.tr(t(pt: 'À Sua Volta', en: 'Around You')),
                style: context.headlineLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              const GoldAccentLine(),
            ],
          ),
        ),

        const SizedBox(width: Spacing.md),

        // Right: language switcher + theme switcher + avatar
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LanguageSwitcher(),
            const ThemeSwitcher(),
            const SizedBox(width: Spacing.xs),
            GestureDetector(
              onTap: () {},
              child: Semantics(
                button: true,
                label: ref.tr(
                  t(pt: 'Perfil do utilizador', en: 'User profile'),
                ),
                excludeSemantics: true,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.goldDim,
                    border: Border.all(color: context.goldBorder, width: 1.5),
                  ),
                  child: Icon(
                    Icons.person_outline_rounded,
                    color: context.gold,
                    size: 22,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // â”€â”€ Hero AR CTA card â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  // Phase 1 CTAs ─────────────────────────────────────────────────────────────

  Widget _buildCTAButtons(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Primary CTA: Explorar com AR
        Semantics(
          button: true,
          label: ref.tr(
            t(
              pt: 'Explorar Lisboa com realidade aumentada',
              en: 'Explore Lisbon with augmented reality',
              es: 'Explorar Lisboa con realidad aumentada',
            ),
          ),
          child: FilledButton.icon(
            key: const Key('cta_explorar_com_ar'),
            onPressed: _arCtaLoading ? null : () => _onExplorarComAR(context),
            icon: _arCtaLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.camera_alt_outlined),
            label: Text(
              ref.tr(
                t(
                  pt: 'Explorar com AR',
                  en: 'Explore with AR',
                  es: 'Explorar con AR',
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: Spacing.sm),

        // Secondary CTA: Explorar sem AR
        Semantics(
          button: true,
          label: ref.tr(
            t(
              pt: 'Explorar panorama sem realidade aumentada',
              en: 'Explore panorama without augmented reality',
              es: 'Explorar panorama sin realidad aumentada',
            ),
          ),
          child: OutlinedButton.icon(
            key: const Key('cta_explorar_sem_ar'),
            onPressed: () {
              ref.read(isNavigatingProvider.notifier).set(true);
              context.go('/panorama');
            },
            icon: const Icon(Icons.map_outlined),
            label: Text(
              ref.tr(
                t(
                  pt: 'Explorar sem AR',
                  en: 'Explore without AR',
                  es: 'Explorar sin AR',
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _onExplorarComAR(BuildContext context) async {
    // AR availability guard: if the device cannot run ARCore/ARKit, navigate
    // directly to offline panorama without requesting camera permission.
    final arAvailability = await ref.read(arAvailabilityProvider.future);
    if (!mounted) return;
    if (arAvailability == ArAvailability.unavailable) {
      ref.read(isNavigatingProvider.notifier).set(true);
      if (mounted) context.go('/panorama');
      return;
    }

    setState(() => _arCtaLoading = true);
    try {
      final requestFn = ref.read(cameraPermissionProvider);
      final status = await requestFn();
      if (!mounted) return;
      if (status.isGranted) {
        ref.read(isNavigatingProvider.notifier).set(true);
        if (mounted) context.go('/panorama');
      } else if (status.isPermanentlyDenied) {
        if (mounted)
          await _showPermissionDialog(context, permanentlyDenied: true);
      } else {
        // Denied (but not permanently) — offer fallback
        if (mounted)
          await _showPermissionDialog(context, permanentlyDenied: false);
      }
    } finally {
      if (mounted) setState(() => _arCtaLoading = false);
    }
  }

  Future<void> _showPermissionDialog(
    BuildContext context, {
    required bool permanentlyDenied,
  }) async {
    return showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(
          ref.tr(
            t(
              pt: 'Permissão de câmera',
              en: 'Camera permission',
              es: 'Permiso de cámara',
            ),
          ),
        ),
        content: Text(
          permanentlyDenied
              ? ref.tr(
                  t(
                    pt: 'Ative a permissão de câmera nas definições do dispositivo para usar AR.',
                    en: 'Enable camera permission in device settings to use AR.',
                    es: 'Activa el permiso de cámara en la configuración del dispositivo para usar AR.',
                  ),
                )
              : ref.tr(
                  t(
                    pt: 'Sem câmera, pode explorar o panorama sem AR.',
                    en: 'Without camera access you can still explore the panorama without AR.',
                    es: 'Sin acceso a la cámara, puede explorar el panorama sin AR.',
                  ),
                ),
        ),
        actions: [
          if (permanentlyDenied)
            TextButton(
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                openAppSettings();
              },
              child: Text(
                ref.tr(
                  t(
                    pt: 'Abrir definições',
                    en: 'Open settings',
                    es: 'Abrir configuración',
                  ),
                ),
              ),
            )
          else
            TextButton(
              key: const Key('permission_denied_fallback'),
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                ref.read(isNavigatingProvider.notifier).set(true);
                context.go('/panorama');
              },
              child: Text(
                ref.tr(
                  t(
                    pt: 'Explorar sem AR',
                    en: 'Explore without AR',
                    es: 'Explorar sin AR',
                  ),
                ),
              ),
            ),
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(
              ref.tr(t(pt: 'Cancelar', en: 'Cancel', es: 'Cancelar')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _heroPressed = true),
      onTapUp: (_) {
        setState(() => _heroPressed = false);
        ref.read(isNavigatingProvider.notifier).set(true);
        context.go('/panorama');
      },
      onTapCancel: () => setState(() => _heroPressed = false),
      child: Semantics(
        button: true,
        label: ref.tr(
          t(
            pt: 'Ativar câmera AR para explorar azulejos',
            en: 'Activate AR camera to explore azulejo tiles',
          ),
        ),
        excludeSemantics: true,
        child: AnimatedScale(
          scale: _heroPressed ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: ClipRRect(
            borderRadius: RadiusTokens.heroCardRadius,
            child: SizedBox(
              height: 180,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Dark gradient background (always dark)
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF1B2D4F), Color(0xFF0D1922)],
                      ),
                    ),
                  ),

                  // Azure radial overlay (left)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(-0.8, 0.0),
                          radius: 0.8,
                          colors: [
                            const Color(0xFF4A9EFF).withValues(alpha: 0.15),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Gold radial overlay (top-right)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(0.8, -0.8),
                          radius: 0.6,
                          colors: [
                            const Color(0xFFF59E0B).withValues(alpha: 0.08),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Decorative tile grid (top-right corner)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: ExcludeSemantics(
                      child: Opacity(
                        opacity: 0.35,
                        child: SizedBox(
                          width: 100,
                          height: 80,
                          child: Wrap(
                            spacing: 3,
                            runSpacing: 3,
                            children: List.generate(
                              16,
                              (_) => Container(
                                width: 20,
                                height: 17,
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF4A9EFF,
                                  ).withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Camera icon (left-center)
                  const Positioned(
                    left: 24,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: Opacity(
                        opacity: 0.3,
                        child: Icon(
                          Icons.photo_camera_outlined,
                          color: Colors.white,
                          size: 52,
                        ),
                      ),
                    ),
                  ),

                  // Bottom gradient overlay
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 100,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.6),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Text content (bottom-left)
                  Positioned(
                    left: 20,
                    right: 16,
                    bottom: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          ref.tr(
                            t(pt: 'TOQUE PARA ATIVAR', en: 'TAP TO ACTIVATE'),
                          ),
                          style: context.dmMicroLabel.copyWith(
                            color: const Color(
                              0xFFF0E6CC,
                            ).withValues(alpha: 0.6),
                            fontSize: 9,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          ref.tr(
                            t(
                              pt: 'Escanear Azulejos',
                              en: 'Scan Azulejo Tiles',
                            ),
                          ),
                          style: context.frauncesDisplay.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFF0E6CC),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          ref.tr(
                            t(
                              pt: 'Aponte a câmera para qualquer painel de azulejos',
                              en: 'Point your camera at any tile panel',
                            ),
                          ),
                          style: context.bodySmall.copyWith(
                            fontSize: 12,
                            color: const Color(
                              0xFFF0E6CC,
                            ).withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Pill button overlay (top-right of card)
                  Positioned(
                    top: 14,
                    right: 14,
                    child: PillButton(
                      label: ref.tr(t(pt: 'â–¶ AR', en: 'â–¶ AR')),
                      onTap: null,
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

  // â”€â”€ Section header â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _buildSectionHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          ref.tr(t(pt: 'Descobertas Recentes', en: 'Recent Discoveries')),
          style: context.frauncesDisplay.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        TextButton(
          onPressed: () {},
          style: TextButton.styleFrom(
            foregroundColor: context.gold,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            minimumSize: const Size(44, 44),
          ),
          child: Text(
            ref.tr(t(pt: 'Ver Todos →', en: 'View All →')),
            style: context.bodySmall.copyWith(
              color: context.gold,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  // â”€â”€ Discovery card â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _buildDiscoveryCard(
    BuildContext context, {
    required IconData icon,
    required TranslatableString title,
    required TranslatableString subtitle,
    required VoidCallback onTap,
  }) {
    return LuxuryCard(
      onTap: onTap,
      child: Row(
        children: [
          // Icon container (52Ã—52 dark gradient)
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1B2D4F), Color(0xFF0D1922)],
              ),
              borderRadius: RadiusTokens.gridCellRadius,
            ),
            child: Icon(icon, color: const Color(0xFFF0E6CC), size: 24),
          ),

          const SizedBox(width: Spacing.md),

          // Title + subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ref.tr(title),
                  style: context.frauncesDisplay.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  ref.tr(subtitle),
                  style: context.bodySmall.copyWith(
                    color: context.muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Gold chevron
          Icon(Icons.chevron_right_rounded, color: context.gold, size: 22),
        ],
      ),
    );
  }
}
