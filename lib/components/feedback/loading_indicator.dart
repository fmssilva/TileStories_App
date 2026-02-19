import 'package:flutter/material.dart';

/// Loading Indicator Widget
///
/// Standard loading state component for async operations.
/// Displays a circular progress indicator with optional message.
///
/// Features:
/// - Theme-aware spinner color
/// - Optional loading message (i18n compatible)
/// - Multiple sizes (small, medium, large)
/// - Centered by default
///
/// Usage:
/// ```dart
/// LoadingIndicator()
/// LoadingIndicator(message: ref.tr(t(pt: 'Carregando...', en: 'Loading...')))
/// LoadingIndicator(size: LoadingSize.small)
/// ```

/// Size options for loading indicator
enum LoadingSize {
  small(20.0, 2.0),
  medium(40.0, 4.0),
  large(60.0, 6.0);

  final double diameter;
  final double strokeWidth;

  const LoadingSize(this.diameter, this.strokeWidth);
}

class LoadingIndicator extends StatelessWidget {
  /// Optional loading message to display below spinner
  final String? message;

  /// Size of the loading indicator
  final LoadingSize size;

  const LoadingIndicator({
    super.key,
    this.message,
    this.size = LoadingSize.medium,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Spinner
          SizedBox(
            width: size.diameter,
            height: size.diameter,
            child: CircularProgressIndicator(
              strokeWidth: size.strokeWidth,
              valueColor: AlwaysStoppedAnimation<Color>(
                theme.colorScheme.primary,
              ),
            ),
          ),

          // Optional message
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
