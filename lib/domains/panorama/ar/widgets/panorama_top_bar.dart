import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/utils/i18n/extensions/context_extensions.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';
import 'package:grande_panorama_ar/utils/i18n/providers/language_provider.dart';
import 'package:grande_panorama_ar/utils/i18n/models/language.dart';
import 'ar_mode_toggle.dart';

/// Semi-transparent floating top bar for the full-screen panorama view.
///
/// ## Design rationale
/// - **No `BackdropFilter`**: backdrop blur causes a ×4 frame-time regression
///   on iOS Impeller in non-static contexts. The panorama top bar is always
///   visible during panning — it is NOT a static overlay. Use
///   `ElevationTokens.level2` bottom shadow + `context.surface.withValues`
///   alpha for visual separation instead.
/// - **No title text**: the panorama content *is* the experience.
/// - Height: [SizeTokens.appBarHeightMobile] (56dp).
/// - Left: back button → `context.go('/')`.
/// - Centre-right: [ARModeToggle] pill (AR Live / Offline status indicator).
/// - Right: options menu → `ModalBottomSheet` (language, theme, help stubs).
class PanoramaTopBar extends ConsumerWidget {
  const PanoramaTopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      bottom: false,
      child: Container(
        height: SizeTokens.appBarHeightMobile,
        decoration: BoxDecoration(
          // Solid semi-transparent surface — NO BackdropFilter.
          color: context.surface.withValues(alpha: 0.92),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: ElevationTokens.level2,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // ── Back button ────────────────────────────────────────────────
            Tooltip(
              message: ref.tr(t(pt: 'Voltar', en: 'Back', es: 'Volver')),
              child: Semantics(
                button: true,
                label: ref.tr(t(pt: 'Voltar', en: 'Back', es: 'Volver')),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                  onPressed: () => context.go('/'),
                ),
              ),
            ),

            const Spacer(),

            // ── AR mode status pill ────────────────────────────────────────
            // ARModeToggle is kept as a named widget class so that integration
            // tests can locate it with find.byType(ARModeToggle).
            const ARModeToggle(),

            const SizedBox(width: Spacing.sm),

            // ── Options menu ───────────────────────────────────────────────
            Tooltip(
              message: ref.tr(t(pt: 'Opções', en: 'Options', es: 'Opciones')),
              child: Semantics(
                button: true,
                label: ref.tr(
                  t(
                    pt: 'Abrir menu de opções',
                    en: 'Open options menu',
                    es: 'Abrir menú de opciones',
                  ),
                ),
                child: IconButton(
                  icon: const Icon(Icons.more_vert_rounded),
                  onPressed: () => _showOptionsSheet(context, ref),
                ),
              ),
            ),
            const SizedBox(width: Spacing.xs),
          ],
        ),
      ),
    );
  }

  void _showOptionsSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(RadiusTokens.md),
        ),
      ),
      builder: (sheetContext) => const _PanoramaOptionsSheet(),
    );
  }
}

/// Options bottom sheet: language switcher (real), theme stub, help stub.
///
/// The language section renders three [RadioListTile]s for PT / EN / ES.
/// Tapping any option immediately calls [LanguageNotifier.setLanguage] and
/// closes the sheet. This is the only non-stub section in Phase 1.
class _PanoramaOptionsSheet extends ConsumerWidget {
  const _PanoramaOptionsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLang = ref.watch(languageProvider);

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: Spacing.lg,
              horizontal: Spacing.md,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Drag handle ───────────────────────────────────────────
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: Spacing.lg),
                    decoration: BoxDecoration(
                      color: context.onSurfaceVariant.withValues(alpha: 0.4),
                      borderRadius: RadiusTokens.radiusSm,
                    ),
                  ),
                ),

                // ── Language section header ───────────────────────────────
                Padding(
                  padding: const EdgeInsets.only(
                    left: Spacing.md,
                    bottom: Spacing.xs,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.language_rounded,
                        size: SizeTokens.iconSm,
                        color: context.onSurfaceVariant,
                      ),
                      const SizedBox(width: Spacing.sm),
                      Text(
                        ref.tr(t(pt: 'Idioma', en: 'Language', es: 'Idioma')),
                        style: context.titleSmall.copyWith(
                          color: context.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Language tiles (checkmark style) ────────────────────
                _LanguageTile(
                  key: const Key('lang_option_pt'),
                  language: Language.portuguese,
                  currentLang: currentLang,
                ),
                _LanguageTile(
                  key: const Key('lang_option_en'),
                  language: Language.english,
                  currentLang: currentLang,
                ),
                _LanguageTile(
                  key: const Key('lang_option_es'),
                  language: Language.spanish,
                  currentLang: currentLang,
                ),

                const Divider(height: Spacing.xl2),

                // ── Theme switcher (real) ─────────────────────────────────
                _ThemeToggleTile(key: const Key('theme_toggle')),

                // ── Help (stub) ───────────────────────────────────────────
                ListTile(
                  leading: const Icon(Icons.help_outline_rounded),
                  title: Text(ref.tr(t(pt: 'Ajuda', en: 'Help', es: 'Ayuda'))),
                  onTap: () => Navigator.of(context).pop(),
                ),

                // ── Settings (stub) ───────────────────────────────────────
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: Text(
                    ref.tr(t(pt: 'Definições', en: 'Settings', es: 'Ajustes')),
                  ),
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A single language choice tile.
///
/// Uses a plain [ListTile] with a trailing checkmark icon to show the selected
/// language. Tapping calls [LanguageNotifier.setLanguage] and closes the sheet.
/// This avoids the deprecated Radio.groupValue / Radio.onChanged API (v3.32+).
class _LanguageTile extends ConsumerWidget {
  const _LanguageTile({
    required this.language,
    required this.currentLang,
    super.key,
  });

  final Language language;
  final Language currentLang;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSelected = language == currentLang;
    return ListTile(
      leading: Text(language.flag, style: const TextStyle(fontSize: 20)),
      title: Text(language.displayName, style: context.bodyMedium),
      trailing: isSelected
          ? Icon(
              Icons.check_rounded,
              color: context.primary,
              size: SizeTokens.iconSm,
            )
          : null,
      selected: isSelected,
      onTap: () => _select(context, ref),
    );
  }

  void _select(BuildContext context, WidgetRef ref) {
    ref.read(languageProvider.notifier).setLanguage(language);
    Navigator.of(context).pop();
  }
}

/// Real theme toggle tile: cycles Light → Dark → System with icon + label.
///
/// Shows the current active mode and lets the user switch to the next one.
/// Identical behaviour to [ThemeSwitcher] (home page) but as a [ListTile]
/// so it fits naturally inside the options bottom sheet.
class _ThemeToggleTile extends ConsumerWidget {
  const _ThemeToggleTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    final (IconData icon, String label) = switch (themeMode) {
      ThemeMode.light => (
        Icons.light_mode_rounded,
        ref.tr(t(pt: 'Tema: Claro', en: 'Theme: Light', es: 'Tema: Claro')),
      ),
      ThemeMode.dark => (
        Icons.dark_mode_rounded,
        ref.tr(t(pt: 'Tema: Escuro', en: 'Theme: Dark', es: 'Tema: Oscuro')),
      ),
      ThemeMode.system => (
        Icons.brightness_auto_rounded,
        ref.tr(
          t(pt: 'Tema: Sistema', en: 'Theme: System', es: 'Tema: Sistema'),
        ),
      ),
    };

    return ListTile(
      leading: Icon(icon),
      title: Text(label, style: context.bodyMedium),
      trailing: Icon(
        Icons.chevron_right_rounded,
        size: SizeTokens.iconSm,
        color: context.onSurfaceVariant,
      ),
      onTap: () {
        ref.read(themeModeProvider.notifier).cycle();
        Navigator.of(context).pop();
      },
    );
  }
}
