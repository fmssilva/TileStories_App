import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../design/design_system.dart';
import '../../../i18n/extensions/context_extensions.dart';
import '../../../i18n/models/translatable_string.dart';
import '../../../design/branding/branding.dart';
import '../../../layout/layout_manager.dart';
import '../../../layout/layout_presets.dart';
import '../../../navigation/navConfig/is_navigating_provider.dart';
import '../widgets/increment_fab.dart';

/// @index-page home
/// @layer domains/home
/// @description Welcome page with hero section and call-to-action to explore panorama
/// @ui-type ConsumerWidget using LayoutManager with preset configuration
/// @app-structure Uses defaultPageBrowser preset with custom body and demo FAB
/// @interactions CTA button navigates to panorama page, FAB increments counter
/// @translations Welcome text and CTA use ref.tr() + inline t()
/// @depends-on layout_manager, layout_presets, increment_fab, branding, context_extensions
/// @domain-usage Landing page demonstrating new layout system with adaptive navigation
///
/// Home Page - Welcome and Hero Section
///
/// This is the main landing page that welcomes users to TileStories.
/// Features a hero section with the app brand, welcome message,
/// and call-to-action to explore the interactive panorama.
///
/// LAYOUT SYSTEM DEMO:
/// - Uses LayoutManager with defaultPageBrowser preset
/// - Automatically adapts: header on web, footer on mobile
/// - Includes demo IncrementFAB to show FAB integration
/// - Body content is built separately and passed to layout
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Configure layout using preset
    return LayoutManager(
      slots: LayoutPresets.defaultPageBrowser(
        context: context,
        body: _buildBody(context, ref),
        fab: const IncrementFAB(),
      ),
    );
  }

  /// Build the page body content
  Widget _buildBody(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;

    return Container(
      // Full screen background with subtle gradient
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [BrandColors.deepBlue50, BrandColors.gold50, Colors.white],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: size.height * 0.05), // Top spacing
            // Hero Section
            _buildHeroSection(context, ref, theme),

            SizedBox(height: size.height * 0.08),

            // Call to Action
            _buildCallToAction(context, ref, theme),

            SizedBox(height: size.height * 0.1),

            // Demo counter display
            _buildCounterDisplay(context, theme),
          ],
        ),
      ),
    );
  }

  /// Build the hero section with brand and welcome message
  Widget _buildHeroSection(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
  ) {
    return Column(
      children: [
        // App Brand (Logo + Name)
        const AppBrand(
          logoSize: 120,
          spacing: 20,
          direction: Axis.vertical,
          mainAxisAlignment: MainAxisAlignment.center,
        ),

        const SizedBox(height: Spacing.xl),

        // Welcome headline
        Text(
          ref.tr(
            t(pt: 'Bem-vindo ao TileStories', en: 'Welcome to TileStories'),
          ),
          style: theme.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: Spacing.md),

        // Subtitle
        Text(
          ref.tr(
            t(
              pt: 'Explore a história de Lisboa através de uma experiência imersiva',
              en: 'Explore Lisbon\'s history through an immersive experience',
            ),
          ),
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /// Build the counter display for demo purposes
  Widget _buildCounterDisplay(BuildContext context, ThemeData theme) {
    return Column(
      children: [
        const Text('Demo Counter (click FAB to increment):'),
        const SizedBox(height: Spacing.sm),
        ValueListenableBuilder<int>(
          valueListenable: appCounter.count,
          builder: (context, value, _) {
            return Text('$value', style: theme.textTheme.headlineMedium);
          },
        ),
      ],
    );
  }

  /// Build the call-to-action section
  Widget _buildCallToAction(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
  ) {
    return Column(
      children: [
        // Feature highlights
        _buildFeatureCard(
          context,
          ref,
          theme,
          icon: Icons.map,
          title: t(pt: 'Panorama Interativo', en: 'Interactive Panorama'),
          description: t(
            pt: 'Navegue por Lisboa e descubra pontos de interesse históricos',
            en: 'Navigate through Lisbon and discover historical points of interest',
          ),
        ),

        const SizedBox(height: Spacing.lg),

        _buildFeatureCard(
          context,
          ref,
          theme,
          icon: Icons.history,
          title: t(pt: 'História Viva', en: 'Living History'),
          description: t(
            pt: 'Conheça as histórias por trás dos monumentos de Lisboa',
            en: 'Learn the stories behind Lisbon\'s monuments',
          ),
        ),

        const SizedBox(height: Spacing.xl),

        // CTA Button
        ElevatedButton.icon(
          onPressed: () {
            ref.read(isNavigatingProvider.notifier).set(true);
            context.go('/panorama');
          },
          icon: const Icon(Icons.explore),
          label: Text(ref.tr(t(pt: 'Ver Panorama', en: 'View Panorama'))),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.xl,
              vertical: Spacing.lg,
            ),
            textStyle: theme.textTheme.titleLarge,
            backgroundColor: BrandColors.deepBlue600,
            foregroundColor: Colors.white,
            elevation: 4,
            shadowColor: BrandColors.deepBlue300,
          ),
        ),

        const SizedBox(height: Spacing.md),

        // Alternative navigation hint
        TextButton(
          onPressed: () {
            ref.read(isNavigatingProvider.notifier).set(true);
            context.go('/explore');
          },
          child: Text(
            ref.tr(
              t(
                pt: 'Ou explorar recursos adicionais →',
                en: 'Or explore additional features →',
              ),
            ),
            style: const TextStyle(
              color: BrandColors.gold600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  /// Build a feature highlight card
  Widget _buildFeatureCard(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme, {
    required IconData icon,
    required TranslatableString title,
    required TranslatableString description,
  }) {
    return Container(
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(Spacing.lg),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(Spacing.md),
            decoration: BoxDecoration(
              color: BrandColors.deepBlue100,
              borderRadius: BorderRadius.circular(Spacing.md),
            ),
            child: Icon(icon, color: BrandColors.deepBlue600, size: 32),
          ),
          const SizedBox(width: Spacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ref.tr(title),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: Spacing.xs),
                Text(
                  ref.tr(description),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
