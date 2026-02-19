import 'package:flutter/material.dart';

/// Empty State Widget
///
/// Standard component for empty results or no-data scenarios.
/// Displays icon, message, and optional action button.
///
/// Features:
/// - Customizable icon (default: inbox icon)
/// - Theme-aware text colors
/// - User-friendly message (i18n compatible)
/// - Optional action button (e.g., "Add first item", "Refresh")
/// - Responsive layout
///
/// Usage:
/// ```dart
/// // Simple empty state
/// EmptyState(
///   message: ref.tr(t(pt: 'Nenhum resultado', en: 'No results')),
/// )
///
/// // With custom icon and action
/// EmptyState(
///   icon: Icons.search_off,
///   message: 'No panoramas found',
///   action: EmptyStateAction(
///     label: 'Create First Panorama',
///     onPressed: () => Navigator.push(...),
///   ),
/// )
/// ```

/// Action button configuration for empty states
class EmptyStateAction {
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  const EmptyStateAction({
    required this.label,
    required this.onPressed,
    this.icon,
  });
}

class EmptyState extends StatelessWidget {
  /// Icon to display (defaults to inbox_outlined)
  final IconData icon;

  /// User-friendly message (should be translated)
  final String message;

  /// Optional secondary message or hint
  final String? description;

  /// Optional action button
  final EmptyStateAction? action;

  const EmptyState({
    super.key,
    this.icon = Icons.inbox_outlined,
    required this.message,
    this.description,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Empty state icon
            Icon(
              icon,
              size: 80,
              color: colorScheme.onSurface.withAlpha((255 * 0.38).round()),
            ),

            const SizedBox(height: 16),

            // Primary message
            Text(
              message,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),

            // Optional description
            if (description != null) ...[
              const SizedBox(height: 8),
              Text(
                description!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withAlpha((255 * 0.6).round()),
                ),
                textAlign: TextAlign.center,
              ),
            ],

            // Optional action button
            if (action != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: action!.onPressed,
                icon: action!.icon != null
                    ? Icon(action!.icon)
                    : const SizedBox.shrink(),
                label: Text(action!.label),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
