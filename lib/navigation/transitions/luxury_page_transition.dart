import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../design/tokens/animation_tokens.dart';

/// Luxury Page Transition
///
/// Creates a [CustomTransitionPage] using the Stone & Gold transition choreography:
///
/// ENTER (incoming page):
///   - Slide from right  (+100% → 0%)
///   - Fade in           (0 → 1)
///
/// EXIT (outgoing page, driven by secondaryAnimation):
///   - Slide to left     (0% → -30%)
///   - Scale down        (1.0 → 0.94) — creates a "push into background" depth
///
/// Both animations use [AnimationTokens.luxurySpring] curve for a silky,
/// decelerating feel. Duration: [AnimationTokens.page] = 600ms.
///
/// ⚠️  NO BackdropFilter blur on transitions — confirmed GPU regression on
/// iOS Impeller (frame time ×4). The scale + slide is sufficient.
///
/// USAGE in router_config.dart:
/// ```dart
/// GoRoute(
///   path: '/',
///   pageBuilder: (context, state) => LuxuryPageTransition.buildPage(
///     key: state.pageKey,
///     child: const HomePage(),
///   ),
/// )
/// ```
class LuxuryPageTransition {
  LuxuryPageTransition._();

  /// Build a [CustomTransitionPage] with the luxury slide transition.
  static CustomTransitionPage<void> buildPage({
    required LocalKey key,
    required Widget child,
  }) {
    return CustomTransitionPage<void>(
      key: key,
      child: child,
      transitionDuration: AnimationTokens.page,
      reverseTransitionDuration: AnimationTokens.page,
      transitionsBuilder: _buildTransitions,
    );
  }

  static Widget _buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // ── Enter: incoming page slides in from right ──────────────────────
    final enterSlide =
        Tween<Offset>(begin: const Offset(1.0, 0), end: Offset.zero).animate(
          CurvedAnimation(
            parent: animation,
            curve: AnimationTokens.luxurySpring,
          ),
        );

    final enterFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: animation, curve: AnimationTokens.luxurySpring),
    );

    // ── Exit: outgoing page slides left + scales away ──────────────────
    final exitSlide =
        Tween<Offset>(begin: Offset.zero, end: const Offset(-0.3, 0)).animate(
          CurvedAnimation(
            parent: secondaryAnimation,
            curve: AnimationTokens.luxurySpring,
          ),
        );

    final exitScale = Tween<double>(begin: 1.0, end: 0.94).animate(
      CurvedAnimation(
        parent: secondaryAnimation,
        curve: AnimationTokens.luxurySpring,
      ),
    );

    // Compose: exit wraps enter which wraps child
    return SlideTransition(
      position: exitSlide,
      child: ScaleTransition(
        scale: exitScale,
        child: FadeTransition(
          opacity: enterFade,
          child: SlideTransition(position: enterSlide, child: child),
        ),
      ),
    );
  }
}
