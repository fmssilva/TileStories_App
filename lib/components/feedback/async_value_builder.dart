import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'loading_indicator.dart';
import 'error_display.dart';
import 'empty_state.dart';

/// AsyncValue Builder Widget
///
/// Standardized widget for handling Riverpod AsyncValue states.
/// Automatically displays loading, error, and data states with consistent UX.
///
/// This widget encapsulates the common `.when()` pattern and provides
/// sensible defaults for loading and error states while allowing customization.
///
/// Features:
/// - Automatic loading state with LoadingIndicator
/// - Automatic error state with ErrorDisplay
/// - Optional empty state detection for collections
/// - Optional custom loading/error/empty widgets
/// - Type-safe data builder
/// - Retry callback integration
///
/// Usage:
/// ```dart
/// // Simple usage with defaults
/// AsyncValueBuilder<List<Panorama>>(
///   value: panoramasAsync,
///   data: (panoramas) => ListView.builder(...),
/// )
///
/// // With custom loading message
/// AsyncValueBuilder<Panorama>(
///   value: panoramaAsync,
///   loadingMessage: ref.tr(t(pt: 'Carregando...', en: 'Loading...')),
///   data: (panorama) => PanoramaDetails(panorama),
/// )
///
/// // With empty state detection
/// AsyncValueBuilder<List<POI>>(
///   value: poisAsync,
///   checkEmpty: (data) => data.isEmpty,
///   emptyMessage: 'No POIs found',
///   data: (pois) => POIList(pois),
/// )
///
/// // With retry and custom error message
/// AsyncValueBuilder<Data>(
///   value: dataAsync,
///   errorMessage: (error) => 'Failed to load: ${error.toString()}',
///   onRetry: () => ref.invalidate(dataProvider),
///   retryText: ref.tr(t(pt: 'Tentar novamente', en: 'Try again')),
///   data: (data) => DataView(data),
/// )
/// ```

class AsyncValueBuilder<T> extends StatelessWidget {
  /// The AsyncValue to build from
  final AsyncValue<T> value;

  /// Builder for the data state
  final Widget Function(T data) data;

  /// Optional custom loading widget
  final Widget? loading;

  /// Optional loading message (used with default LoadingIndicator)
  final String? loadingMessage;

  /// Optional loading size (used with default LoadingIndicator)
  final LoadingSize loadingSize;

  /// Optional custom error widget builder
  final Widget Function(Object error, StackTrace stackTrace)? error;

  /// Optional error message generator (used with default ErrorDisplay)
  final String Function(Object error)? errorMessage;

  /// Optional retry callback for error state
  final VoidCallback? onRetry;

  /// Optional retry button text (used with default ErrorDisplay)
  final String? retryText;

  /// Optional empty state check (e.g., for empty lists)
  final bool Function(T data)? checkEmpty;

  /// Optional custom empty widget
  final Widget? empty;

  /// Optional empty message (used with default EmptyState)
  final String? emptyMessage;

  /// Optional empty description (used with default EmptyState)
  final String? emptyDescription;

  /// Optional empty action (used with default EmptyState)
  final EmptyStateAction? emptyAction;

  /// Optional empty icon (used with default EmptyState)
  final IconData? emptyIcon;

  const AsyncValueBuilder({
    super.key,
    required this.value,
    required this.data,
    this.loading,
    this.loadingMessage,
    this.loadingSize = LoadingSize.medium,
    this.error,
    this.errorMessage,
    this.onRetry,
    this.retryText,
    this.checkEmpty,
    this.empty,
    this.emptyMessage,
    this.emptyDescription,
    this.emptyAction,
    this.emptyIcon,
  });

  @override
  Widget build(BuildContext context) {
    return value.when(
      // Loading state
      loading: () {
        if (loading != null) return loading!;

        return LoadingIndicator(
          message: loadingMessage,
          size: loadingSize,
        );
      },

      // Error state
      error: (err, stack) {
        if (error != null) return error!(err, stack);

        final message = errorMessage?.call(err) ?? 'An error occurred';

        return ErrorDisplay(
          message: message,
          onRetry: onRetry,
          retryText: retryText,
          error: err,
          stackTrace: stack,
        );
      },

      // Data state
      data: (d) {
        // Check if data is empty (if checker provided)
        if (checkEmpty != null && checkEmpty!(d)) {
          if (empty != null) return empty!;

          return EmptyState(
            icon: emptyIcon ?? Icons.inbox_outlined,
            message: emptyMessage ?? 'No data available',
            description: emptyDescription,
            action: emptyAction,
          );
        }

        return data(d);
      },
    );
  }
}
