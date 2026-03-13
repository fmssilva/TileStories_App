import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/design_system.dart';
import '../../utils/i18n/extensions/context_extensions.dart';
import '../../utils/i18n/models/translatable_string.dart';
import '../../layout/layout_manager.dart';
import '../../layout/layout_presets.dart';
import '../../navigation/histConfig/is_navigating_provider.dart';

///
/// Error Page
///
/// Shown when navigation fails or user visits unknown route.
/// Provides options to go back or return home.
/// Uses LayoutManager for consistent navigation and responsive design.
class ErrorPage extends ConsumerWidget {
  final String error;
  final String? path;

  const ErrorPage({super.key, required this.error, this.path});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint('[ERR] path=$path error=$error');
    return LayoutManager(
      slots: LayoutPresets.defaultPageBrowser(
        context: context,
        body: _buildBody(context, ref),
      ),
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600),
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Error icon with brand color
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                size: 60,
                color: Theme.of(context).colorScheme.error,
              ),
            ),

            const SizedBox(height: Spacing.xl),

            // Title with i18n
            Text(
              ref.tr(
                t(pt: 'Ops! Página Não Encontrada', en: 'Oops! Page Not Found'),
              ),
              textAlign: TextAlign.center,
              style: context.headlineMedium.copyWith(
                color: Theme.of(context).colorScheme.error,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: Spacing.md),

            // Description
            Text(
              ref.tr(
                t(
                  pt: 'A página que você está procurando não existe.',
                  en: 'The page you\'re looking for doesn\'t exist.',
                ),
              ),
              textAlign: TextAlign.center,
              style: context.bodyLarge.copyWith(
                color: context.onSurface.withValues(alpha: 0.7),
              ),
            ),

            // Show path if provided
            if (path != null) ...[
              const SizedBox(height: Spacing.md),
              Container(
                padding: const EdgeInsets.all(Spacing.md),
                decoration: BoxDecoration(
                  color: context.surfaceContainerHighest,
                  borderRadius: RadiusTokens.radiusMd,
                  border: Border.all(
                    color: context.outline.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.link_off,
                      size: 16,
                      color: context.onSurface.withValues(alpha: 0.5),
                    ),
                    const SizedBox(width: Spacing.sm),
                    Flexible(
                      child: Text(
                        path!,
                        textAlign: TextAlign.center,
                        style: context.bodySmall.copyWith(
                          color: context.onSurface.withValues(alpha: 0.5),
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: Spacing.xl * 2),

            // Action buttons with brand styling
            Wrap(
              spacing: Spacing.md,
              runSpacing: Spacing.md,
              alignment: WrapAlignment.center,
              children: [
                // Go Back button
                ElevatedButton.icon(
                  onPressed: () {
                    // Try to go back using GoRouter
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      // If can't go back, go home
                      ref.read(isNavigatingProvider.notifier).set(true);
                      context.go('/');
                    }
                  },
                  icon: const Icon(Icons.arrow_back),
                  label: Text(ref.tr(t(pt: 'Voltar', en: 'Go Back'))),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.secondary,
                    foregroundColor: context.onSecondary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: Spacing.lg,
                      vertical: Spacing.md,
                    ),
                  ),
                ),

                // Go Home button
                ElevatedButton.icon(
                  onPressed: () {
                    ref.read(isNavigatingProvider.notifier).set(true);
                    context.go('/');
                  },
                  icon: const Icon(Icons.home),
                  label: Text(ref.tr(t(pt: 'Ir para Início', en: 'Go Home'))),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.primary,
                    foregroundColor: context.onPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: Spacing.lg,
                      vertical: Spacing.md,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Keep old name for backward compatibility
class NotFoundPage extends ErrorPage {
  const NotFoundPage({super.key}) : super(error: 'Page not found', path: null);
}
