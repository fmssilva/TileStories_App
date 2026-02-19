import 'package:flutter/material.dart';

/// Simple counter controller for demonstration purposes.
///
/// STUDENT NOTE: This is a minimal state management example using ValueNotifier.
/// It keeps counter state outside widgets, allowing multiple widgets to read
/// and modify the same counter.
///
/// WHY ValueNotifier?
/// - Simple: Just a value that notifies listeners when changed
/// - Efficient: Only rebuilds widgets that listen to it
/// - No dependencies: Pure Flutter, no state management packages
///
/// REAL APP NOTE: For production, you'd use Riverpod providers instead.
class CounterController {
  final ValueNotifier<int> count = ValueNotifier<int>(0);

  void increment() => count.value++;

  void dispose() => count.dispose();
}

/// Singleton instance shared across app
/// In a real app, this would be a Riverpod provider
final CounterController appCounter = CounterController();

/// Reusable increment FAB for demonstration.
///
/// STUDENT NOTE: This is a simple FAB that increments a shared counter.
/// It's used to demonstrate how FABs work with the layout system.
///
/// FEATURES:
/// - Increments shared counter
/// - Shows tooltip
/// - Can be wrapped in AdaptiveFab for orientation adaptation
///
/// USAGE:
/// ```dart
/// LayoutPresets.defaultPageBrowser(
///   context: context,
///   body: MyContent(),
///   fab: const IncrementFAB(),
/// )
/// ```
class IncrementFAB extends StatelessWidget {
  final String? tooltip;

  const IncrementFAB({super.key, this.tooltip});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: appCounter.increment,
      tooltip: tooltip ?? 'Increment',
      child: const Icon(Icons.add),
    );
  }
}
