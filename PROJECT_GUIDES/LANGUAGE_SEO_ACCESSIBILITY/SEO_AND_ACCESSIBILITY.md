# SEO & Accessibility Guide

**Project**: TileStories App
**Last Updated**: 2024
**Status**: Living Document

---

## Table of Contents

1. [SEO for Flutter Web](#seo-for-flutter-web)
2. [Accessibility Implementation](#accessibility-implementation)
3. [Best Practices](#best-practices)
4. [Testing & Validation](#testing--validation)
5. [Maintenance Checklist](#maintenance-checklist)

---

## SEO for Flutter Web

### 1. Meta Tags (in `web/index.html`)

```html
<!-- Essential Meta Tags -->
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<!-- SEO Meta Tags -->
<title>TileStories - Interactive AR Panorama Stories</title>
<meta name="description" content="Explore immersive panoramic stories with augmented reality. Discover points of interest, navigate through rich multimedia content.">
<meta name="keywords" content="panorama, AR, augmented reality, stories, interactive map, tourism">
<meta name="author" content="TileStories">

<!-- Open Graph (Facebook, LinkedIn) -->
<meta property="og:title" content="TileStories - Interactive AR Panorama Stories">
<meta property="og:description" content="Explore immersive panoramic stories with augmented reality">
<meta property="og:image" content="https://tilestories.com/og-image.jpg">
<meta property="og:url" content="https://tilestories.com">
<meta property="og:type" content="website">

<!-- Twitter Card -->
<meta name="twitter:card" content="summary_large_image">
<meta name="twitter:title" content="TileStories - Interactive AR Panorama Stories">
<meta name="twitter:description" content="Explore immersive panoramic stories with augmented reality">
<meta name="twitter:image" content="https://tilestories.com/twitter-image.jpg">

<!-- Canonical URL -->
<link rel="canonical" href="https://tilestories.com/">
```

### 2. Structured Data (JSON-LD)

Add to `web/index.html` before `</body>`:

```html
<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@type": "WebApplication",
  "name": "TileStories",
  "description": "Interactive AR Panorama Stories",
  "applicationCategory": "NavigationApplication",
  "operatingSystem": "Web, iOS, Android",
  "offers": {
    "@type": "Offer",
    "price": "0",
    "priceCurrency": "USD"
  },
  "aggregateRating": {
    "@type": "AggregateRating",
    "ratingValue": "4.5",
    "ratingCount": "100"
  }
}
</script>
```

### 3. Sitemap (`web/sitemap.xml`)

```xml
<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  <url>
    <loc>https://tilestories.com/</loc>
    <lastmod>2024-01-01</lastmod>
    <changefreq>weekly</changefreq>
    <priority>1.0</priority>
  </url>
  <url>
    <loc>https://tilestories.com/panorama</loc>
    <lastmod>2024-01-01</lastmod>
    <changefreq>weekly</changefreq>
    <priority>0.8</priority>
  </url>
  <!-- Add more routes -->
</urlset>
```

### 4. Robots.txt (`web/robots.txt`)

```
User-agent: *
Allow: /
Sitemap: https://tilestories.com/sitemap.xml

# Block if needed
# Disallow: /admin
# Disallow: /api
```

### 5. Flutter Web SEO Considerations

**Challenges**:
- Flutter renders content client-side (JavaScript)
- Search engines may not execute JavaScript properly
- Initial load shows loading indicator only

**Solutions**:

#### A. Server-Side Rendering (SSR)
Consider tools like:
- [flutter_web_prerender](https://pub.dev/packages/flutter_web_prerender)
- Static site generation for key pages
- Use Firebase Hosting with prerendering

#### B. Deep Linking
```dart
// In router_config.dart
GoRoute(
  path: '/panorama/:id',
  builder: (context, state) {
    final id = state.pathParameters['id']!;
    return PanoramaPage(id: id);
  },
)
```

#### C. Loading Screen with Content
```html
<!-- In web/index.html -->
<body>
  <div id="loading">
    <h1>TileStories - Interactive AR Panorama</h1>
    <p>Explore immersive stories with augmented reality...</p>
    <noscript>
      <p>This application requires JavaScript to run.</p>
    </noscript>
  </div>
  <script src="main.dart.js"></script>
</body>
```

### 6. Performance & SEO

**Core Web Vitals** (Google ranking factors):
- **LCP** (Largest Contentful Paint): < 2.5s
- **FID** (First Input Delay): < 100ms
- **CLS** (Cumulative Layout Shift): < 0.1

**Optimization**:
```yaml
# In pubspec.yaml
flutter:
  assets:
    - assets/images/  # Optimize images (WebP format)
  
# Use code splitting
flutter build web --split-debug-info --tree-shake-icons
```

### 7. Language & Localization SEO

```html
<!-- In web/index.html -->
<html lang="en">

<!-- Add alternate language versions -->
<link rel="alternate" hreflang="en" href="https://tilestories.com/en">
<link rel="alternate" hreflang="es" href="https://tilestories.com/es">
<link rel="alternate" hreflang="fr" href="https://tilestories.com/fr">
<link rel="alternate" hreflang="x-default" href="https://tilestories.com">
```

---

## Accessibility Implementation

### 1. Semantic Widgets (Flutter)

#### Navigation Tabs
```dart
Widget _buildTab({
  required BuildContext context,
  required NavItem item,
  required bool isActive,
  bool isFocused = false,
}) {
  return Semantics(
    container: true,
    button: true,
    label: item.label, // Clear label
    hint: hasChildren 
        ? 'Navigation tab with submenu. Double tap to expand' 
        : 'Navigation tab. Double tap to navigate',
    selected: isActive,
    focused: isFocused,
    enabled: true,
    child: /* widget */,
  );
}
```

#### Accordion Items
```dart
Semantics(
  button: true,
  label: item.label,
  hint: hasChildren 
      ? (isExpanded ? 'Expanded. Double tap to collapse' : 'Collapsed. Double tap to expand')
      : 'Double tap to navigate',
  expanded: hasChildren ? isExpanded : null,
  selected: isActive,
  inMutuallyExclusiveGroup: true,
  child: /* widget */,
)
```

#### Images
```dart
Semantics(
  image: true,
  label: 'Panoramic view of landmark name',
  child: Image.asset('assets/images/panorama.jpg'),
)
```

#### Buttons
```dart
Semantics(
  button: true,
  label: 'Play audio guide',
  hint: 'Starts audio narration for this location',
  enabled: isAudioAvailable,
  child: IconButton(...),
)
```

### 2. Keyboard Navigation

#### Implementation Pattern
```dart
class _NavTabsRowState extends ConsumerState<NavTabsRow> {
  final FocusNode _focusNode = FocusNode();
  int _focusedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focusNode,
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;

        // Arrow Left/Right
        if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
          setState(() => _focusedIndex = (_focusedIndex - 1) % total);
          return KeyEventResult.handled;
        }
        
        // Enter/Space to activate
        if (event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.space) {
          _activateFocusedItem();
          return KeyEventResult.handled;
        }

        // Escape to close menus
        if (event.logicalKey == LogicalKeyboardKey.escape) {
          _closeMenus();
          return KeyEventResult.handled;
        }

        return KeyEventResult.ignored;
      },
      child: /* widget */,
    );
  }
}
```

### 3. Focus Management

```dart
// Focus visible indicator
Container(
  decoration: BoxDecoration(
    border: isFocused 
        ? Border.all(color: BrandColors.deepBlue500, width: 2)
        : null,
  ),
  child: /* widget */,
)

// Skip to main content
Semantics(
  button: true,
  label: 'Skip to main content',
  child: TextButton(
    onPressed: () {
      _mainContentFocusNode.requestFocus();
    },
    child: const Text('Skip to main content'),
  ),
)
```

### 4. Color Contrast

**WCAG AA Requirements**:
- Normal text (< 18pt): 4.5:1 contrast ratio
- Large text (≥ 18pt or bold ≥ 14pt): 3:1 contrast ratio
- UI components: 3:1 contrast ratio

**Testing**:
```dart
// Use design system with tested colors
// In design_system.dart
class BrandColors {
  // Background: #FFFFFF (white)
  // Text: #333333 (dark gray) - Ratio: 12.6:1 ✅
  // Primary: #0066CC (deep blue) - Ratio: 7.0:1 ✅
  // Error: #D32F2F (red) - Ratio: 5.5:1 ✅
}
```

### 5. Text Scaling

```dart
// Use scalable text
Text(
  'Label',
  style: context.bodyMedium, // Respects user font size settings
)

// Test with different text scales
// In Flutter DevTools: Accessibility > Text Scale Factor (1.0 - 3.0)
```

### 6. Motion & Animation

```dart
// Respect reduced motion preference
class AnimatedWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    
    return AnimatedRotation(
      turns: isExpanded ? 0.25 : 0.0,
      duration: reduceMotion 
          ? Duration.zero 
          : const Duration(milliseconds: 200),
      child: Icon(Icons.chevron_right),
    );
  }
}
```

---

## Best Practices

### 1. Semantic HTML (for web/index.html)

```html
<body>
  <!-- Landmark roles -->
  <header role="banner">
    <nav role="navigation" aria-label="Main navigation">
      <!-- Navigation will be rendered by Flutter -->
    </nav>
  </header>
  
  <main role="main" id="main-content">
    <!-- Main content rendered by Flutter -->
  </main>
  
  <footer role="contentinfo">
    <!-- Footer content -->
  </footer>
</body>
```

### 2. Form Accessibility

```dart
// Text input
Semantics(
  textField: true,
  label: 'Search locations',
  hint: 'Enter location name or keyword',
  child: TextField(
    decoration: InputDecoration(
      labelText: 'Search',
      hintText: 'Enter location name',
    ),
  ),
)

// Form validation
Semantics(
  liveRegion: true, // Announces errors immediately
  child: Text(
    errorMessage,
    style: TextStyle(color: Colors.red),
  ),
)
```

### 3. Loading States

```dart
Semantics(
  label: 'Loading panorama content',
  child: CircularProgressIndicator(),
)

// Or with live region for screen readers
Semantics(
  liveRegion: true,
  label: isLoading ? 'Loading...' : 'Content loaded',
  child: isLoading 
      ? CircularProgressIndicator()
      : ContentWidget(),
)
```

### 4. Error Handling

```dart
Semantics(
  label: 'Error: Failed to load panorama',
  hint: 'Try refreshing the page or check your internet connection',
  button: true, // If there's a retry button
  child: ErrorWidget(
    message: 'Failed to load',
    onRetry: () => retry(),
  ),
)
```

### 5. Internationalization (i18n)

```dart
// Use translations for all user-facing text
Text(ref.tr('nav.home'))
Text(ref.tr('panorama.loading'))

// In translations
{
  "en": {
    "nav.home": "Home",
    "panorama.loading": "Loading panorama..."
  },
  "es": {
    "nav.home": "Inicio",
    "panorama.loading": "Cargando panorama..."
  }
}
```

---

## Testing & Validation

### 1. Automated Testing

```dart
// Widget test for accessibility
testWidgets('Navigation tabs are accessible', (tester) async {
  await tester.pumpWidget(MyApp());
  
  // Verify semantic labels
  expect(
    find.bySemanticsLabel('Home navigation tab'),
    findsOneWidget,
  );
  
  // Test keyboard navigation
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  
  // Verify navigation occurred
  expect(find.text('Home Page'), findsOneWidget);
});
```

### 2. Screen Reader Testing

| Platform | Tool      | How to Enable               |
| -------- | --------- | --------------------------- |
| Windows  | NVDA      | Download from nvaccess.org  |
| Windows  | JAWS      | Commercial license required |
| macOS    | VoiceOver | Cmd+F5                      |
| iOS      | VoiceOver | Settings > Accessibility    |
| Android  | TalkBack  | Settings > Accessibility    |

**Test Checklist**:
- [ ] Navigate through all pages
- [ ] Verify labels are announced
- [ ] Test form inputs
- [ ] Verify button actions
- [ ] Check expanded/collapsed states
- [ ] Test focus order

### 3. Manual Testing

```bash
# Test keyboard navigation
- Tab through all interactive elements
- Shift+Tab to go backwards
- Enter/Space to activate buttons
- Arrow keys for custom navigation
- Escape to close menus/dialogs

# Test with different zoom levels
- 100%, 150%, 200%, 300%
- Text should not overflow
- Layout should adapt

# Test with different font sizes
# In browser: Settings > Appearance > Font Size
# In Flutter: MediaQuery textScaleFactor

# Test with high contrast mode
# Windows: Alt+Shift+PrintScreen
# macOS: System Preferences > Accessibility > Display
```

### 4. Automated Tools

#### Lighthouse (Chrome DevTools)
```bash
# Run Lighthouse audit
1. Open Chrome DevTools
2. Go to Lighthouse tab
3. Select "Accessibility"
4. Click "Generate report"

# Target scores:
- Accessibility: 90+
- SEO: 90+
- Performance: 90+
```

#### aXe DevTools
```bash
# Install extension
# Chrome: chrome.google.com/webstore (search "aXe DevTools")
# Firefox: addons.mozilla.org (search "aXe DevTools")

# Run audit
1. Open DevTools
2. Go to aXe tab
3. Click "Scan All of My Page"
4. Review and fix issues
```

#### Flutter Accessibility Scanner
```dart
// In widget tests
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/semantics.dart';

testWidgets('Widget is accessible', (tester) async {
  await tester.pumpWidget(MyWidget());
  
  // Find semantic nodes
  final semantics = tester.getSemantics(find.byType(MyWidget));
  
  // Verify semantics
  expect(semantics.label, isNotEmpty);
  expect(semantics.isButton, isTrue);
});
```

### 5. SEO Testing Tools

```bash
# Google Search Console
- Submit sitemap
- Monitor crawl errors
- Check mobile usability
- Review Core Web Vitals

# Structured Data Testing Tool
https://search.google.com/structured-data/testing-tool

# PageSpeed Insights
https://pagespeed.web.dev/

# Mobile-Friendly Test
https://search.google.com/test/mobile-friendly
```

---

## Maintenance Checklist

### Weekly
- [ ] Review accessibility errors in CI/CD
- [ ] Check for broken links
- [ ] Monitor Core Web Vitals

### Monthly
- [ ] Run full Lighthouse audit
- [ ] Test with screen readers
- [ ] Update sitemap.xml
- [ ] Review analytics for 404 errors
- [ ] Check all translations are up-to-date

### Quarterly
- [ ] Comprehensive accessibility audit
- [ ] Test on different devices
- [ ] Review and update meta tags
- [ ] Check structured data validity
- [ ] Update Open Graph images

### Yearly
- [ ] Full WCAG 2.1 AA compliance review
- [ ] Update accessibility documentation
- [ ] Review and update SEO strategy
- [ ] Train team on new accessibility features
- [ ] Conduct user testing with assistive tech users

---

## Resources

### Accessibility
- [Flutter Accessibility Guide](https://docs.flutter.dev/development/accessibility-and-localization/accessibility)
- [WCAG 2.1 Guidelines](https://www.w3.org/WAI/WCAG21/quickref/)
- [WebAIM Contrast Checker](https://webaim.org/resources/contrastchecker/)
- [Inclusive Components](https://inclusive-components.design/)

### SEO
- [Google Search Central](https://developers.google.com/search)
- [Flutter Web SEO](https://docs.flutter.dev/development/platform-integration/web)
- [Schema.org Documentation](https://schema.org/)
- [Open Graph Protocol](https://ogp.me/)

### Testing
- [NVDA Screen Reader](https://www.nvaccess.org/)
- [aXe DevTools](https://www.deque.com/axe/devtools/)
- [Lighthouse CI](https://github.com/GoogleChrome/lighthouse-ci)

---

## Conclusion

Implementing proper SEO and accessibility is not just about compliance—it's about creating an inclusive experience that works for everyone. This guide provides the foundation; continuous testing and iteration are key to maintaining excellence.

**Remember**: 
- Accessibility is a journey, not a destination
- SEO is built on quality content and good UX
- Test with real users and real assistive technologies
- Keep learning and adapting to new standards
