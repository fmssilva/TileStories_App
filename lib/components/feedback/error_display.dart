import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Error Display Widget
///
/// Standard error state component for failed async operations.
/// Displays error icon, message, and optional retry button.
///
/// Features:
/// - Theme-aware error colors
/// - User-friendly error message (i18n compatible)
/// - Optional retry button with callback
/// - Optional error details (shown in debug mode only)
/// - Responsive layout
///
/// Usage:
/// ```dart
/// ErrorDisplay(
///   message: ref.tr(t(pt: 'Erro ao carregar', en: 'Loading error')),
///   onRetry: () => ref.invalidate(dataProvider),
///   retryText: ref.tr(t(pt: 'Tentar novamente', en: 'Try again')),
/// )
///
/// // With error details (debug mode)
/// ErrorDisplay(
///   message: 'Failed to load',
///   onRetry: () => retry(),
///   error: error,
///   retryText: 'Retry',
/// )
/// ```

class ErrorDisplay extends StatelessWidget {
  /// User-friendly error message (should be translated)
  final String message;

  /// Optional callback for retry button
  final VoidCallback? onRetry;

  /// Optional retry button text (should be translated)
  final String? retryText;

  /// Optional error object for debug details
  final Object? error;

  /// Optional stack trace for debug details
  final StackTrace? stackTrace;

  const ErrorDisplay({
    super.key,
    required this.message,
    this.onRetry,
    this.retryText,
    this.error,
    this.stackTrace,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final errorColor = theme.colorScheme.error;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Error icon
            Icon(
              Icons.error_outline,
              size: 64,
              color: errorColor,
            ),

            const SizedBox(height: 16),

            // Error message
            Text(
              message,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 24),

            // Retry button (if callback provided)
            if (onRetry != null)
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(retryText ?? 'Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                ),
              ),

            // Debug error details (only in debug mode)
            if (kDebugMode && error != null) ...[
              const SizedBox(height: 24),
              ExpansionTile(
                title: Text(
                  'Debug Details',
                  style: theme.textTheme.labelSmall,
                ),
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.errorContainer
                          .withAlpha((255 * 0.3).round()),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Error: ${error.toString()}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontFamily: 'monospace',
                            color: errorColor,
                          ),
                        ),
                        if (stackTrace != null) ...[
                          const SizedBox(height: 8),
                          const Divider(),
                          const SizedBox(height: 8),
                          Text(
                            'Stack Trace:',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            stackTrace.toString(),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontFamily: 'monospace',
                              fontSize: 10,
                            ),
                            maxLines: 10,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
