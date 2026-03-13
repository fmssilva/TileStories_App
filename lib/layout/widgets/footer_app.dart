import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/design_system.dart';
import '../../utils/i18n/extensions/context_extensions.dart';
import '../../utils/i18n/models/translatable_string.dart';
import '../../navigation/navConfig/current_route_provider.dart';
import '../../navigation/histConfig/is_navigating_provider.dart';

/// Luxury bottom navigation bar for mobile/app layouts.
///
/// Dark: frosted gradient (transparent → stone900) background, gold active icons.
/// Light: ivory surface with gold top border, gold active items.
///
/// 4 nav items: Home, Map, Saved, Profile.
/// Reads [currentRouteProvider] for active highlighting.
/// All labels use [ref.tr()] for i18n (PT/EN).
class FooterApp extends ConsumerWidget {
  const FooterApp({super.key});

  static const _items = [
    _NavItem(
      icon: Icons.home_rounded,
      path: '/',
      labelPt: 'Início',
      labelEn: 'Home',
    ),
    _NavItem(
      icon: Icons.map_rounded,
      path: '/map',
      labelPt: 'Mapa',
      labelEn: 'Map',
    ),
    _NavItem(
      icon: Icons.bookmark_rounded,
      path: '/saved',
      labelPt: 'Guardado',
      labelEn: 'Saved',
    ),
    _NavItem(
      icon: Icons.person_rounded,
      path: '/profile',
      labelPt: 'Perfil',
      labelEn: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentRoute = ref.watch(currentRouteProvider);
    final isDark = context.isDarkMode;

    return Semantics(
      label: ref.tr(
        const TranslatableString(
          pt: 'Navegação principal',
          en: 'Main navigation',
        ),
      ),
      container: true,
      child: _LuxuryNavBackground(
        isDark: isDark,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: _items.map((item) {
                final isActive =
                    currentRoute == item.path ||
                    (item.path == '/' && currentRoute.isEmpty);
                return _NavButton(
                  item: item,
                  isActive: isActive,
                  isDark: isDark,
                  onTap: () {
                    if (!isActive) {
                      ref.read(isNavigatingProvider.notifier).set(true);
                      context.go(item.path);
                    }
                  },
                  label: ref.tr(
                    TranslatableString(pt: item.labelPt, en: item.labelEn),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Private helpers
// ─────────────────────────────────────────────────────────────────────────────

class _NavItem {
  final IconData icon;
  final String path;
  final String labelPt;
  final String labelEn;

  const _NavItem({
    required this.icon,
    required this.path,
    required this.labelPt,
    required this.labelEn,
  });
}

/// Theme-aware background container (gradient dark / solid+border light).
class _LuxuryNavBackground extends StatelessWidget {
  final bool isDark;
  final Widget child;

  const _LuxuryNavBackground({required this.isDark, required this.child});

  @override
  Widget build(BuildContext context) {
    if (isDark) {
      return DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Color(0xF50E0C08)],
          ),
        ),
        child: child,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.surface.withValues(alpha: 0.96),
        border: Border(top: BorderSide(color: context.goldBorder, width: 1)),
      ),
      child: child,
    );
  }
}

/// Individual nav button — icon + label, active/inactive states.
class _NavButton extends StatelessWidget {
  final _NavItem item;
  final bool isActive;
  final bool isDark;
  final VoidCallback onTap;
  final String label;

  const _NavButton({
    required this.item,
    required this.isActive,
    required this.isDark,
    required this.onTap,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = context.gold;
    final inactiveColor = isDark ? context.parchment : context.muted;

    Widget iconWidget = Icon(
      item.icon,
      size: 24,
      color: isActive ? activeColor : inactiveColor,
    );

    if (isActive && isDark) {
      // Gold icon shadow in dark mode
      iconWidget = Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: activeColor.withValues(alpha: 0.45),
              blurRadius: 6,
              spreadRadius: 0,
            ),
          ],
        ),
        child: iconWidget,
      );
    }

    if (!isActive) {
      iconWidget = Opacity(opacity: 0.35, child: iconWidget);
    }

    return Semantics(
      button: true,
      selected: isActive,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        splashColor: context.goldDim,
        highlightColor: Colors.transparent,
        child: SizedBox(
          width: 64,
          height: 64,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              iconWidget,
              const SizedBox(height: 4),
              if (!isActive)
                Opacity(
                  opacity: 0.35,
                  child: Text(
                    label,
                    style: context.dmMicroLabel.copyWith(
                      fontSize: 10,
                      color: isDark ? context.parchment : context.muted,
                      letterSpacing: 0,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                )
              else
                Text(
                  label,
                  style: context.dmMicroLabel.copyWith(
                    fontSize: 10,
                    color: activeColor,
                    fontWeight: isDark ? FontWeight.w500 : FontWeight.w600,
                    letterSpacing: 0,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
