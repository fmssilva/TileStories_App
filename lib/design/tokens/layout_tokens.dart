// Layout Tokens - Max-Width Constants
//
// Defines maximum width constraints for different content types.
// Prevents ultra-wide layouts and maintains optimal readability.

/// Max-width constants for layout constraints
class LayoutTokens {
  LayoutTokens._(); // Prevent instantiation

  // Standard content widths
  static const double maxContentWidth = 1200.0; // Default max-width
  static const double readingWidth = 720.0; // Optimal line length for text
  static const double formWidth = 600.0; // Forms, login, signup
  static const double narrowFormWidth = 400.0; // OTP, quick inputs
  static const double dashboardWidth = 1400.0; // Data tables, analytics
  /// Same as [Breakpoints.wide] — intentional: ultra-wide layouts start at
  /// the wide desktop breakpoint (1600px) for hero / marketing sections.
  static const double ultraWideWidth = 1600.0; // Marketing, hero sections
}

/// Content type categories for semantic max-width selection
enum ContentType {
  standard, // 1200px - General pages
  reading, // 720px - Articles, documentation
  form, // 600px - Login, signup
  narrowForm, // 400px - OTP, quick inputs
  dashboard, // 1400px - Data tables
  ultraWide, // 1600px - Marketing pages
}

/// Get max-width value for content type
double getMaxWidth(ContentType type) {
  return switch (type) {
    ContentType.standard => LayoutTokens.maxContentWidth,
    ContentType.reading => LayoutTokens.readingWidth,
    ContentType.form => LayoutTokens.formWidth,
    ContentType.narrowForm => LayoutTokens.narrowFormWidth,
    ContentType.dashboard => LayoutTokens.dashboardWidth,
    ContentType.ultraWide => LayoutTokens.ultraWideWidth,
  };
}
