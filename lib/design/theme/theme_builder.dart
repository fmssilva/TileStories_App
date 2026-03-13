// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'color_scheme_builder.dart';
import '../tokens/spacing_tokens.dart';
import '../tokens/typography_tokens.dart';
import '../tokens/radius_tokens.dart';
import '../tokens/elevation_tokens.dart';

/// ThemeData Builder
///
/// Constructs complete Material 3 ThemeData from design tokens.
/// Centralizes all theme configuration in one place.
///
/// ARCHITECTURE PHILOSOPHY:
/// - Single source of truth for all styling
/// - Component themes inherit from design tokens
/// - No inline styling in widgets
/// - Maintains consistency across the app
/// - Easy to update entire app theme
///
/// WHY THIS APPROACH?
/// - Separation of concerns (tokens → theme → widgets)
/// - Prevents style duplication
/// - Makes redesigns trivial (change tokens, rebuild theme)
/// - Enforces design system compliance
/// - Scales to enterprise-level apps
///
/// USAGE:
/// ```dart
/// final theme = ThemeBuilder.buildLight();
/// final darkTheme = ThemeBuilder.buildDark();
/// ```
class ThemeBuilder {
  // Prevent instantiation
  ThemeBuilder._();

  // ==========================================================================
  // MAIN BUILD METHODS
  // ==========================================================================

  /// Build light theme with TileStories brand styling
  static ThemeData buildLight() {
    return _buildTheme(Brightness.light);
  }

  /// Build dark theme with TileStories brand styling
  static ThemeData buildDark() {
    return _buildTheme(Brightness.dark);
  }

  // ==========================================================================
  // CORE THEME BUILDER
  // ==========================================================================

  /// Internal method to build ThemeData for given brightness
  static ThemeData _buildTheme(Brightness brightness) {
    // Get color scheme from ColorSchemeBuilder
    final colorScheme = ColorSchemeBuilder.buildColorScheme(brightness);
    final semanticColors = ColorSchemeBuilder.buildSemanticColors(brightness);

    // Build text theme
    final textTheme = TypographyTokens.buildTextTheme(
      displayColor: colorScheme.onSurface,
      bodyColor: colorScheme.onSurface,
    );

    return ThemeData(
      // ======================================================================
      // CORE CONFIGURATION
      // ======================================================================
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: brightness,

      // ======================================================================
      // EXTENSIONS
      // ======================================================================
      // Add custom theme extensions (SemanticColors, etc.)
      extensions: [semanticColors],

      // ======================================================================
      // TYPOGRAPHY
      // ======================================================================
      textTheme: textTheme,

      // ======================================================================
      // SCAFFOLD
      // ======================================================================
      scaffoldBackgroundColor: colorScheme.surface,

      // ======================================================================
      // APP BAR THEME
      // ======================================================================
      appBarTheme: _buildAppBarTheme(colorScheme, textTheme),

      // ======================================================================
      // CARD THEME
      // ======================================================================
      cardTheme: _buildCardTheme(colorScheme),

      // ======================================================================
      // BUTTON THEMES
      // ======================================================================
      elevatedButtonTheme: _buildElevatedButtonTheme(colorScheme),
      filledButtonTheme: _buildFilledButtonTheme(colorScheme),
      outlinedButtonTheme: _buildOutlinedButtonTheme(colorScheme),
      textButtonTheme: _buildTextButtonTheme(colorScheme),
      iconButtonTheme: _buildIconButtonTheme(colorScheme),

      // ======================================================================
      // FLOATING ACTION BUTTON THEME
      // ======================================================================
      floatingActionButtonTheme: _buildFabTheme(colorScheme),

      // ======================================================================
      // INPUT DECORATION THEME
      // ======================================================================
      inputDecorationTheme: _buildInputTheme(colorScheme),

      // ======================================================================
      // BOTTOM SHEET THEME
      // ======================================================================
      bottomSheetTheme: _buildBottomSheetTheme(colorScheme),

      // ======================================================================
      // DIALOG THEME
      // ======================================================================
      dialogTheme: _buildDialogTheme(colorScheme, textTheme),

      // ======================================================================
      // DIVIDER THEME
      // ======================================================================
      dividerTheme: _buildDividerTheme(colorScheme),

      // ======================================================================
      // CHIP THEME
      // ======================================================================
      chipTheme: _buildChipTheme(colorScheme, textTheme),

      // ======================================================================
      // SNACKBAR THEME
      // ======================================================================
      snackBarTheme: _buildSnackBarTheme(colorScheme),

      // ======================================================================
      // NAVIGATION BAR THEME
      // ======================================================================
      navigationBarTheme: _buildNavigationBarTheme(colorScheme),

      // ======================================================================
      // NAVIGATION RAIL THEME
      // ======================================================================
      navigationRailTheme: _buildNavigationRailTheme(colorScheme),

      // ======================================================================
      // BOTTOM NAVIGATION BAR THEME
      // ======================================================================
      bottomNavigationBarTheme: _buildBottomNavigationBarTheme(colorScheme),

      // ======================================================================
      // TAB BAR THEME
      // ======================================================================
      tabBarTheme: _buildTabBarTheme(colorScheme, textTheme),

      // ======================================================================
      // TOOLTIP THEME
      // ======================================================================
      tooltipTheme: _buildTooltipTheme(colorScheme),

      // ======================================================================
      // LIST TILE THEME
      // ======================================================================
      listTileTheme: _buildListTileTheme(colorScheme),

      // ======================================================================
      // SWITCH THEME
      // ======================================================================
      switchTheme: _buildSwitchTheme(colorScheme),

      // ======================================================================
      // CHECKBOX THEME
      // ======================================================================
      checkboxTheme: _buildCheckboxTheme(colorScheme),

      // ======================================================================
      // RADIO THEME
      // ======================================================================
      radioTheme: _buildRadioTheme(colorScheme),

      // ======================================================================
      // SLIDER THEME
      // ======================================================================
      sliderTheme: _buildSliderTheme(colorScheme),

      // ======================================================================
      // PROGRESS INDICATOR THEME
      // ======================================================================
      progressIndicatorTheme: _buildProgressIndicatorTheme(colorScheme),

      // ======================================================================
      // ICON THEME
      // ======================================================================
      iconTheme: _buildIconTheme(colorScheme),
      primaryIconTheme: _buildPrimaryIconTheme(colorScheme),

      // ======================================================================
      // BADGE THEME
      // ======================================================================
      badgeTheme: _buildBadgeTheme(colorScheme),

      // ======================================================================
      // DRAWER THEME
      // ======================================================================
      drawerTheme: _buildDrawerTheme(colorScheme),

      // ======================================================================
      // POPUP MENU THEME
      // ======================================================================
      popupMenuTheme: _buildPopupMenuTheme(colorScheme),

      // ======================================================================
      // MENU THEME
      // ======================================================================
      menuTheme: _buildMenuTheme(colorScheme),

      // ======================================================================
      // SEARCH BAR THEME
      // ======================================================================
      searchBarTheme: _buildSearchBarTheme(colorScheme),

      // ======================================================================
      // TIME PICKER THEME
      // ======================================================================
      timePickerTheme: _buildTimePickerTheme(colorScheme),

      // ======================================================================
      // DATE PICKER THEME
      // ======================================================================
      datePickerTheme: _buildDatePickerTheme(colorScheme),

      // ======================================================================
      // DROPDOWN MENU THEME (Material 3 DropdownMenu)
      // ======================================================================
      dropdownMenuTheme: _buildDropdownMenuTheme(colorScheme),

      // ======================================================================
      // EXPANSION TILE THEME
      // ======================================================================
      expansionTileTheme: _buildExpansionTileTheme(colorScheme),
    );
  }

  // ==========================================================================
  // COMPONENT THEME BUILDERS
  // ==========================================================================

  /// App Bar Theme
  static AppBarTheme _buildAppBarTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return AppBarTheme(
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      elevation: ElevationTokens.appBar,
      scrolledUnderElevation: ElevationTokens.appBarScrolled,
      surfaceTintColor: colorScheme.surfaceContainerHighest,
      centerTitle: false,
      titleSpacing: Spacing.lg,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        color: colorScheme.onSurface,
        fontWeight: TypographyTokens.semiBold,
      ),
      systemOverlayStyle: colorScheme.brightness == Brightness.light
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
    );
  }

  /// Card Theme
  static CardThemeData _buildCardTheme(ColorScheme colorScheme) {
    return CardThemeData(
      color: colorScheme.surface,
      elevation: ElevationTokens.card,
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(
        borderRadius: RadiusTokens.cardRadius,
      ),
      clipBehavior: Clip.antiAlias,
    );
  }

  /// Elevated Button Theme
  ///
  /// NOTE: In Material 3, ElevatedButton renders with a tonal fill
  /// (`secondaryContainer` background) when the default style is used.
  /// Here we override `backgroundColor` to `primary` for stronger brand
  /// presence. This makes `ElevatedButton` visually distinct from
  /// `FilledButton` (which also uses `primary`): the difference is that
  /// `ElevatedButton` adds a shadow on press/hover. Use `FilledButton` for
  /// flat primary actions and `ElevatedButton` only when you need the
  /// shadow to communicate "this floats above the surface" (e.g. FABs,
  /// sticky CTAs on cards).
  static ElevatedButtonThemeData _buildElevatedButtonTheme(
    ColorScheme colorScheme,
  ) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: ElevationTokens.button,
        padding: Spacing.insetsButton,
        shape: RoundedRectangleBorder(borderRadius: RadiusTokens.buttonRadius),
        textStyle: const TextStyle(
          fontSize: TypographyTokens.labelLarge,
          fontWeight: TypographyTokens.semiBold,
        ),
      ),
    );
  }

  /// Filled Button Theme (Material 3)
  static FilledButtonThemeData _buildFilledButtonTheme(
    ColorScheme colorScheme,
  ) {
    final isLight = colorScheme.brightness == Brightness.light;
    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        // Luxury rounded shape — 14px per §5.9
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        elevation: isLight ? 2 : 0,
        shadowColor: isLight
            ? colorScheme.primary.withValues(alpha: 0.25)
            : Colors.transparent,
      ),
    );
  }

  /// Outlined Button Theme
  static OutlinedButtonThemeData _buildOutlinedButtonTheme(
    ColorScheme colorScheme,
  ) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colorScheme.primary,
        padding: Spacing.insetsButton,
        shape: RoundedRectangleBorder(borderRadius: RadiusTokens.buttonRadius),
        side: BorderSide(color: colorScheme.outline, width: 1),
      ),
    );
  }

  /// Text Button Theme
  static TextButtonThemeData _buildTextButtonTheme(ColorScheme colorScheme) {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colorScheme.primary,
        padding: Spacing.insetsButton,
        shape: RoundedRectangleBorder(borderRadius: RadiusTokens.buttonRadius),
      ),
    );
  }

  /// Icon Button Theme
  static IconButtonThemeData _buildIconButtonTheme(ColorScheme colorScheme) {
    return IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: colorScheme.onSurface,
        padding: const EdgeInsets.all(Spacing.iconButtonPadding),
        // Ensure minimum 48×48 tap target per Material accessibility guidelines
        minimumSize: const Size(48, 48),
      ),
    );
  }

  /// Floating Action Button Theme
  static FloatingActionButtonThemeData _buildFabTheme(ColorScheme colorScheme) {
    return FloatingActionButtonThemeData(
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
      elevation: ElevationTokens.fab,
      shape: RoundedRectangleBorder(borderRadius: RadiusTokens.fabRadius),
    );
  }

  /// Input Decoration Theme
  static InputDecorationTheme _buildInputTheme(ColorScheme colorScheme) {
    return InputDecorationTheme(
      filled: true,
      fillColor: colorScheme.surfaceContainerHighest,
      border: OutlineInputBorder(
        borderRadius: RadiusTokens.inputRadius,
        borderSide: BorderSide(color: colorScheme.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: RadiusTokens.inputRadius,
        borderSide: BorderSide(color: colorScheme.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: RadiusTokens.inputRadius,
        borderSide: BorderSide(color: colorScheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: RadiusTokens.inputRadius,
        borderSide: BorderSide(color: colorScheme.error),
      ),
      contentPadding: Spacing.insetsLg,
    );
  }

  /// Bottom Sheet Theme
  static BottomSheetThemeData _buildBottomSheetTheme(ColorScheme colorScheme) {
    return BottomSheetThemeData(
      backgroundColor: colorScheme.surface,
      elevation: ElevationTokens.bottomSheet,
      shape: RoundedRectangleBorder(
        borderRadius: RadiusTokens.bottomSheetRadius,
      ),
      clipBehavior: Clip.antiAlias,
    );
  }

  /// Dialog Theme
  static DialogThemeData _buildDialogTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return DialogThemeData(
      backgroundColor: colorScheme.surface,
      elevation: ElevationTokens.dialog,
      shape: RoundedRectangleBorder(borderRadius: RadiusTokens.dialogRadius),
      titleTextStyle: textTheme.headlineSmall?.copyWith(
        color: colorScheme.onSurface,
      ),
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }

  /// Divider Theme
  static DividerThemeData _buildDividerTheme(ColorScheme colorScheme) {
    return DividerThemeData(
      color: colorScheme.outlineVariant,
      thickness: 1,
      space: Spacing.lg,
    );
  }

  /// Chip Theme
  static ChipThemeData _buildChipTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return ChipThemeData(
      backgroundColor: colorScheme.surfaceContainerHighest,
      selectedColor: colorScheme.secondaryContainer,
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.chipHorizontal,
        vertical: Spacing.chipVertical,
      ),
      labelStyle: textTheme.labelMedium,
      shape: RoundedRectangleBorder(borderRadius: RadiusTokens.chipRadius),
    );
  }

  /// SnackBar Theme
  static SnackBarThemeData _buildSnackBarTheme(ColorScheme colorScheme) {
    return SnackBarThemeData(
      backgroundColor: colorScheme.inverseSurface,
      contentTextStyle: TextStyle(color: colorScheme.onInverseSurface),
      behavior: SnackBarBehavior.floating,
      elevation: ElevationTokens.snackbar,
      shape: RoundedRectangleBorder(borderRadius: RadiusTokens.snackbarRadius),
    );
  }

  /// Navigation Bar Theme (Material 3)
  static NavigationBarThemeData _buildNavigationBarTheme(
    ColorScheme colorScheme,
  ) {
    return NavigationBarThemeData(
      backgroundColor: colorScheme.surface,
      elevation: ElevationTokens.bottomNavigation,
      indicatorColor: colorScheme.secondaryContainer,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    );
  }

  /// Navigation Rail Theme
  static NavigationRailThemeData _buildNavigationRailTheme(
    ColorScheme colorScheme,
  ) {
    return NavigationRailThemeData(
      backgroundColor: colorScheme.surface,
      elevation: ElevationTokens.navigationRail,
      indicatorColor: colorScheme.secondaryContainer,
      labelType: NavigationRailLabelType.all,
    );
  }

  /// Bottom Navigation Bar Theme (Legacy)
  static BottomNavigationBarThemeData _buildBottomNavigationBarTheme(
    ColorScheme colorScheme,
  ) {
    return BottomNavigationBarThemeData(
      backgroundColor: colorScheme.surface,
      selectedItemColor: colorScheme.primary,
      unselectedItemColor: colorScheme.onSurfaceVariant,
      elevation: ElevationTokens.bottomNavigation,
      type: BottomNavigationBarType.fixed,
    );
  }

  /// Tab Bar Theme
  static TabBarThemeData _buildTabBarTheme(
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return TabBarThemeData(
      labelColor: colorScheme.primary,
      unselectedLabelColor: colorScheme.onSurfaceVariant,
      indicatorColor: colorScheme.primary,
      labelStyle: textTheme.labelLarge?.copyWith(
        fontWeight: TypographyTokens.semiBold,
      ),
      unselectedLabelStyle: textTheme.labelLarge,
    );
  }

  /// Tooltip Theme
  static TooltipThemeData _buildTooltipTheme(ColorScheme colorScheme) {
    return TooltipThemeData(
      decoration: BoxDecoration(
        color: colorScheme.inverseSurface,
        borderRadius: RadiusTokens.tooltipRadius,
      ),
      textStyle: TextStyle(
        color: colorScheme.onInverseSurface,
        fontSize: TypographyTokens.bodySmall,
      ),
      padding: const EdgeInsets.all(Spacing.tooltipPadding),
    );
  }

  /// List Tile Theme
  static ListTileThemeData _buildListTileTheme(ColorScheme colorScheme) {
    return ListTileThemeData(
      contentPadding: Spacing.insetsListItem,
      tileColor: colorScheme.surface,
      selectedTileColor: colorScheme.secondaryContainer,
      iconColor: colorScheme.onSurfaceVariant,
    );
  }

  /// Switch Theme
  static SwitchThemeData _buildSwitchTheme(ColorScheme colorScheme) {
    return SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colorScheme.primary;
        }
        return colorScheme.outline;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colorScheme.primaryContainer;
        }
        return colorScheme.surfaceContainerHighest;
      }),
    );
  }

  /// Checkbox Theme
  static CheckboxThemeData _buildCheckboxTheme(ColorScheme colorScheme) {
    return CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colorScheme.primary;
        }
        return null;
      }),
    );
  }

  /// Radio Theme
  static RadioThemeData _buildRadioTheme(ColorScheme colorScheme) {
    return RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colorScheme.primary;
        }
        return null;
      }),
    );
  }

  /// Slider Theme
  static SliderThemeData _buildSliderTheme(ColorScheme colorScheme) {
    return SliderThemeData(
      activeTrackColor: colorScheme.primary,
      inactiveTrackColor: colorScheme.surfaceContainerHighest,
      thumbColor: colorScheme.primary,
    );
  }

  /// Progress Indicator Theme
  static ProgressIndicatorThemeData _buildProgressIndicatorTheme(
    ColorScheme colorScheme,
  ) {
    return ProgressIndicatorThemeData(color: colorScheme.primary);
  }

  /// Icon Theme
  static IconThemeData _buildIconTheme(ColorScheme colorScheme) {
    return IconThemeData(color: colorScheme.onSurface, size: 24);
  }

  /// Primary Icon Theme
  static IconThemeData _buildPrimaryIconTheme(ColorScheme colorScheme) {
    return IconThemeData(color: colorScheme.primary, size: 24);
  }

  /// Badge Theme
  static BadgeThemeData _buildBadgeTheme(ColorScheme colorScheme) {
    return BadgeThemeData(
      backgroundColor: colorScheme.error,
      textColor: colorScheme.onError,
      padding: const EdgeInsets.all(Spacing.badgePadding),
    );
  }

  /// Drawer Theme
  static DrawerThemeData _buildDrawerTheme(ColorScheme colorScheme) {
    return DrawerThemeData(
      backgroundColor: colorScheme.surface,
      elevation: ElevationTokens.navigationDrawer,
    );
  }

  /// Popup Menu Theme
  static PopupMenuThemeData _buildPopupMenuTheme(ColorScheme colorScheme) {
    return PopupMenuThemeData(
      color: colorScheme.surface,
      elevation: ElevationTokens.dropdown,
      shape: RoundedRectangleBorder(borderRadius: RadiusTokens.radiusMd),
    );
  }

  /// Menu Theme (Material 3)
  static MenuThemeData _buildMenuTheme(ColorScheme colorScheme) {
    return MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStateProperty.all(colorScheme.surface),
        elevation: WidgetStateProperty.all(ElevationTokens.dropdown),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: RadiusTokens.radiusMd),
        ),
      ),
    );
  }

  /// Search Bar Theme (Material 3)
  static SearchBarThemeData _buildSearchBarTheme(ColorScheme colorScheme) {
    return SearchBarThemeData(
      backgroundColor: WidgetStateProperty.all(
        colorScheme.surfaceContainerHighest,
      ),
      elevation: WidgetStateProperty.all(ElevationTokens.searchBar),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(borderRadius: RadiusTokens.inputRadius),
      ),
    );
  }

  /// Time Picker Theme (Material 3)
  static TimePickerThemeData _buildTimePickerTheme(ColorScheme colorScheme) {
    return TimePickerThemeData(
      backgroundColor: colorScheme.surface,
      dialBackgroundColor: colorScheme.surfaceContainerHighest,
      dialHandColor: colorScheme.primary,
      dialTextColor: colorScheme.onSurface,
      hourMinuteColor: colorScheme.surfaceContainerHighest,
      hourMinuteTextColor: colorScheme.onSurface,
      dayPeriodColor: colorScheme.surfaceContainerHighest,
      dayPeriodTextColor: colorScheme.onSurface,
      shape: RoundedRectangleBorder(borderRadius: RadiusTokens.dialogRadius),
      hourMinuteShape: RoundedRectangleBorder(
        borderRadius: RadiusTokens.radiusMd,
      ),
    );
  }

  /// Date Picker Theme (Material 3)
  static DatePickerThemeData _buildDatePickerTheme(ColorScheme colorScheme) {
    return DatePickerThemeData(
      backgroundColor: colorScheme.surface,
      headerBackgroundColor: colorScheme.primary,
      headerForegroundColor: colorScheme.onPrimary,
      dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colorScheme.primary;
        }
        return null;
      }),
      dayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colorScheme.onPrimary;
        }
        return colorScheme.onSurface;
      }),
      todayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colorScheme.primary;
        }
        return null;
      }),
      todayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colorScheme.onPrimary;
        }
        return colorScheme.primary;
      }),
      shape: RoundedRectangleBorder(borderRadius: RadiusTokens.dialogRadius),
      elevation: ElevationTokens.dialog,
    );
  }

  /// Dropdown Menu Theme (Material 3 [DropdownMenu] widget)
  static DropdownMenuThemeData _buildDropdownMenuTheme(
    ColorScheme colorScheme,
  ) {
    return DropdownMenuThemeData(
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: RadiusTokens.inputRadius,
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: RadiusTokens.inputRadius,
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: RadiusTokens.inputRadius,
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Spacing.lg,
          vertical: Spacing.sm,
        ),
      ),
      menuStyle: MenuStyle(
        backgroundColor: WidgetStateProperty.all(colorScheme.surface),
        elevation: WidgetStateProperty.all(ElevationTokens.dropdown),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: RadiusTokens.radiusMd),
        ),
      ),
    );
  }

  /// Expansion Tile Theme
  static ExpansionTileThemeData _buildExpansionTileTheme(
    ColorScheme colorScheme,
  ) {
    return ExpansionTileThemeData(
      backgroundColor: colorScheme.surface,
      collapsedBackgroundColor: colorScheme.surface,
      textColor: colorScheme.onSurface,
      collapsedTextColor: colorScheme.onSurface,
      iconColor: colorScheme.primary,
      collapsedIconColor: colorScheme.onSurfaceVariant,
      tilePadding: const EdgeInsets.symmetric(
        horizontal: Spacing.lg,
        vertical: Spacing.xs,
      ),
      childrenPadding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
      shape: const Border(),
      collapsedShape: const Border(),
    );
  }
}
