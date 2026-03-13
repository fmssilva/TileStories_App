import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../components/dot_texture.dart';
import '../components/gold_aura.dart';
import '../theme/theme_extensions.dart';

/// Luxury Scaffold
///
/// Screen wrapper that provides the Stone & Gold atmospheric background.
/// Wraps any screen body with:
///   1. Theme-aware gradient background (dark: stone radial / light: ivory linear)
///   2. DotTexture overlay (subtle gold dot grid)
///   3. GoldAura decorative glows (top-right + bottom-left)
///   4. SafeArea containing the actual [child] content
///
/// USAGE — wrap the content slot of a LayoutManager body:
/// ```dart
/// LayoutManager(
///   slots: LayoutPresets.defaultPageBrowser(
///     context: context,
///     body: LuxuryScaffold(child: MyContent()),
///   ),
/// )
/// ```
///
/// For the AR camera page set [showAura] = false to avoid visual interference
/// with the live camera feed.
///
/// NOTE: LuxuryScaffold sets Scaffold.backgroundColor to Colors.transparent.
/// The parent LayoutManager / MaterialApp must NOT set an opaque background,
/// otherwise the gradient will be hidden.
class LuxuryScaffold extends ConsumerWidget {
  /// Screen body content
  final Widget child;

  /// Whether to render the decorative GoldAura glows (default true)
  final bool showAura;

  const LuxuryScaffold({super.key, required this.child, this.showAura = true});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── 1. Theme-aware background gradient ────────────────────────
          _ThemeBackground(isDark: isDark),

          // ── 2. Dot texture overlay ────────────────────────────────────
          DotTexture(color: context.dotTextureTint),

          // ── 3. Gold aura decorative glows ─────────────────────────────
          if (showAura) ...[
            GoldAura(
              size: 320,
              alignment: const Alignment(0.8, -0.8),
              color: context.goldGlow,
            ),
            GoldAura(
              size: 200,
              alignment: const Alignment(-0.8, 0.6),
              color: context.goldGlow,
              opacity: 0.7,
            ),
          ],

          // ── 4. SafeArea containing the page content ───────────────────
          SafeArea(child: child),
        ],
      ),
    );
  }
}

/// Private widget: renders the theme-appropriate background gradient.
class _ThemeBackground extends StatelessWidget {
  final bool isDark;
  const _ThemeBackground({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: isDark ? _darkGradient : _lightGradient,
      ),
      child: const SizedBox.expand(),
    );
  }

  /// Dark mode: deep stone radial gradient — warm charcoal centre, cool black edges
  static const RadialGradient _darkGradient = RadialGradient(
    center: Alignment(0.2, -0.6),
    radius: 1.2,
    colors: [Color(0xFF1A1208), Color(0xFF0A0A0A)],
  );

  /// Light mode: ivory linear gradient — warm cream flowing top-left to bottom-right
  static const LinearGradient _lightGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFEF9EE), Color(0xFFFDF6E3), Color(0xFFFEF5E0)],
  );
}
