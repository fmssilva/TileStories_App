import 'package:flutter/material.dart';

/// Animation Tokens — Standard durations and curves
///
/// Centralises all animation timing so the app has a consistent motion feel.
/// Using named tokens instead of arbitrary values (e.g. Duration(milliseconds: 237))
/// makes it easy to adjust the overall animation pace in one place.
///
/// Usage:
/// ```dart
/// AnimatedContainer(
///   duration: AnimationTokens.medium,
///   curve: AnimationTokens.easeOut,
///   ...
/// )
/// ```
abstract final class AnimationTokens {
  // ==================== DURATIONS ====================

  /// 100ms — instant feedback (button press ripple, icon swap)
  static const Duration fast = Duration(milliseconds: 100);

  /// 200ms — micro-interactions (fade in/out, scale hover, tooltip)
  static const Duration medium = Duration(milliseconds: 200);

  /// 300ms — standard transitions (page element entrance, expand/collapse)
  static const Duration slow = Duration(milliseconds: 300);

  /// 500ms — emphasis transitions (hero enter, bottom sheet rise)
  static const Duration verySlow = Duration(milliseconds: 500);

  // ==================== CURVES ====================

  /// Standard ease-out — elements entering the screen
  static const Curve easeOut = Curves.easeOutCubic;

  /// Standard ease-in — elements leaving the screen
  static const Curve easeIn = Curves.easeInCubic;

  /// Smooth in-and-out — elements moving within the screen
  static const Curve easeInOut = Curves.easeInOutCubic;

  /// Springy overshoot — playful elements (FAB pop, success badge)
  static const Curve spring = Curves.elasticOut;

  // ==========================================================================
  // LUXURY MOTION TOKENS
  // ==========================================================================
  // Smooth deceleration curve matching prototype cubic-bezier(0.16, 1, 0.3, 1).
  // Feels like silk — starts fast, decelerates smoothly with no overshoot.
  // Use for: reveal entrances, page transitions, progress bar fill.

  /// Luxury spring curve — CSS equivalent: cubic-bezier(0.16, 1, 0.3, 1)
  static const Curve luxurySpring = Cubic(0.16, 1.0, 0.3, 1.0);

  // ── Durations for specific luxury patterns ──────────────────────────────

  /// Reveal animation duration — 550ms
  /// Use for: RevealAnimation widget entrance
  static const Duration reveal = Duration(milliseconds: 550);

  /// Page transition duration — 600ms
  /// Use for: LuxuryPageTransition CustomTransitionPage
  static const Duration page = Duration(milliseconds: 600);

  /// Slow float duration — 4 seconds
  /// Use for: SlowFloat widget gentle bob animation
  static const Duration float = Duration(seconds: 4);

  /// Progress bar fill duration — 1000ms
  /// Use for: GoldProgressBar animated fill
  static const Duration bar = Duration(milliseconds: 1000);

  // ── Staggered reveal delays r1–r5 ─────────────────────────────────────
  // Use as `delay` parameter in RevealAnimation for staggered entrances.

  /// Stagger delay 1 — 100ms
  static const Duration r1 = Duration(milliseconds: 100);

  /// Stagger delay 2 — 200ms
  static const Duration r2 = Duration(milliseconds: 200);

  /// Stagger delay 3 — 300ms
  static const Duration r3 = Duration(milliseconds: 300);

  /// Stagger delay 4 — 400ms
  static const Duration r4 = Duration(milliseconds: 400);

  /// Stagger delay 5 — 500ms
  static const Duration r5 = Duration(milliseconds: 500);
}
