# 🎯 TileStories Design System Implementation Guide

**For AI Agents: Complete guide to implementing new domains using the current design system architecture.**

---

## 📋 Current Architecture Overview

The TileStories design system uses a **token-based architecture** with **composition pattern** for layouts. All design concerns are centralized in the `/design` folder.

### Core Principles
- ✅ **Token-first**: All values come from design tokens
- ✅ **Composition over inheritance**: Layout components compose atomically
- ✅ **Single source of truth**: No duplicated constants
- ✅ **Semantic naming**: Colors, spacing, etc. have meaning
- ✅ **Accessibility first**: Contrast ratios, touch targets, text scaling

---

## 🏗️ Architecture Layers

### 1. **Design Tokens** (`/design/tokens/`)
Raw values and semantic mappings.

#### Primitive Tokens (`tokens/primitives/`)
```dart
// brand_colors.dart - Tonal palettes (50-900 scale)
BrandColors.deepBlue50   // Lightest tint
BrandColors.deepBlue500  // Base brand color
BrandColors.deepBlue900  // Darkest shade
```

#### Semantic Tokens (`tokens/semantic/`)
```dart
// semantic_colors.dart - ThemeExtension
final semantic = Theme.of(context).extension<SemanticColors>()!;
semantic.success    // Green for positive feedback
semantic.warning    // Amber for cautions
semantic.info       // Blue for information
```

#### System Tokens (`tokens/`)
```dart
// spacing_tokens.dart
Spacing.xs = 4.0   // Extra small
Spacing.md = 16.0  // Medium (default)
Spacing.xl3 = 32.0 // Extra large

// breakpoints.dart
Breakpoints.mobile = 600
Breakpoints.tablet = 840
Breakpoints.desktop = 1200

// layout_tokens.dart
LayoutTokens.maxContentWidth = 1200.0
LayoutTokens.readingWidth = 720.0
LayoutTokens.formWidth = 600.0
```

### 2. **Theme System** (`/design/theme/`)
Transforms tokens into Material 3 themes.

```dart
// app_theme.dart - Public API
MaterialApp(
  theme: AppTheme.light(),
  darkTheme: AppTheme.dark(),
  themeMode: ThemeMode.system,
)

// theme_extensions.dart - Convenience access
context.primary           // ColorScheme.primary
context.success           // Semantic success color
context.isMobile          // Responsive breakpoint
context.headlineMedium    // Typography style
```

### 3. **Layout System** (`/design/layout/`)
**Composition-based atomic components.**

#### Atomic Components
```dart
// max_width_box.dart - Width constraint only
MaxWidthBox(
  maxWidth: LayoutTokens.formWidth,  // 600px
  child: MyForm(),
)

// centered_content.dart - Centering only
CenteredContent(
  child: MyContent(),
)

// responsive_padding.dart - Adaptive padding only
ResponsivePadding(
  child: MyContent(),
)
```

#### Composite Components
```dart
// responsive_container.dart - Full layout wrapper
ResponsiveContainer(
  maxWidth: LayoutTokens.readingWidth,  // 720px
  contentType: ContentType.reading,
  child: ArticleText(),
)
```

#### Global Application
```dart
// MainLayout applies constraints globally
MainLayout(
  constrainWidth: true,        // Apply max-width
  maxWidth: 1200,             // Custom width (optional)
  contentType: ContentType.standard, // Semantic width (optional)
  child: MyPageContent(),
)
```

---

## 🎨 Implementing New Domains

### Step 1: Choose Layout Strategy

**For new pages/screens:**

#### Option A: Use Global Constraints (Recommended)
```dart
// MainLayout handles width constraints automatically
class MyNewPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MainLayout(
      child: MyPageContent(),
      // Optional: override defaults
      // maxWidth: LayoutTokens.dashboardWidth,
      // contentType: ContentType.form,
    );
  }
}
```

#### Option B: Custom Layout Composition
```dart
// Compose atomic components for custom layouts
class MyCustomLayout extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ResponsivePadding(
        child: CenteredContent(
          child: MaxWidthBox(
            maxWidth: LayoutTokens.formWidth,
            child: MyFormContent(),
          ),
        ),
      ),
    );
  }
}
```

### Step 2: Use Design Tokens

**NEVER hardcode values. Always use tokens:**

#### ✅ Correct Usage
```dart
// Colors
Container(color: context.primary)
Text('Success!', style: TextStyle(color: context.success))

// Spacing
Padding(padding: EdgeInsets.all(Spacing.md))
SizedBox(height: Spacing.lg)

// Typography
Text('Title', style: context.headlineMedium)

// Radius
BorderRadius.circular(RadiusTokens.md)

// Elevation
Card(elevation: ElevationTokens.card)

// Breakpoints
if (context.isMobile) {
  return MobileLayout();
} else if (context.isTablet) {
  return TabletLayout();
} else {
  return DesktopLayout();
}
```

#### ❌ Incorrect Usage (Never Do This)
```dart
// Don't hardcode!
Container(color: Colors.blue)
Padding(padding: EdgeInsets.all(16.0))
Text('Title', style: TextStyle(fontSize: 24))
BorderRadius.circular(12.0)
if (MediaQuery.of(context).size.width < 600) { ... }
```

### Step 3: Handle Responsive Design

#### Breakpoint-Aware Components
```dart
class ResponsiveCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(
        context.isMobile ? Spacing.sm : Spacing.md
      ),
      child: Padding(
        padding: EdgeInsets.all(
          context.isMobile ? Spacing.md : Spacing.lg
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Card Title',
              style: context.isMobile
                ? context.titleMedium
                : context.titleLarge,
            ),
            SizedBox(height: Spacing.sm),
            Text(
              'Card content...',
              style: context.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
```

#### Grid Layouts
```dart
class ResponsiveGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final crossAxisCount = context.isMobile ? 1 :
                          context.isTablet ? 2 : 3;

    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: Spacing.md,
        mainAxisSpacing: Spacing.md,
      ),
      itemBuilder: (context, index) => MyGridItem(),
    );
  }
}
```

### Step 4: Implement Forms

#### Form Layout Pattern
```dart
class MyForm extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ResponsiveContainer(
      contentType: ContentType.form,  // 600px width
      child: Form(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Form Title',
              style: context.headlineSmall,
            ),
            SizedBox(height: Spacing.lg),

            // Form fields
            TextFormField(
              decoration: InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(RadiusTokens.md),
                ),
              ),
            ),
            SizedBox(height: Spacing.md),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    child: Text('Cancel'),
                  ),
                ),
                SizedBox(width: Spacing.md),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    child: Text('Submit'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```

### Step 5: Handle Navigation

#### Bottom Navigation (Mobile)
```dart
class MobileNavigation extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      items: [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.explore),
          label: 'Explore',
        ),
      ],
      currentIndex: 0,
      onTap: (index) {
        // Handle navigation
      },
    );
  }
}
```

#### Navigation Rail (Tablet)
```dart
class TabletNavigation extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return NavigationRail(
      destinations: [
        NavigationRailDestination(
          icon: Icon(Icons.home),
          label: Text('Home'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.explore),
          label: Text('Explore'),
        ),
      ],
      selectedIndex: 0,
      onDestinationSelected: (index) {
        // Handle navigation
      },
    );
  }
}
```

#### Sidebar (Desktop)
```dart
class DesktopSidebar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      color: context.surface,
      child: Column(
        children: [
          // Logo
          Padding(
            padding: EdgeInsets.all(Spacing.lg),
            child: Text(
              'TileStories',
              style: context.headlineSmall,
            ),
          ),

          // Navigation items
          ListTile(
            leading: Icon(Icons.home),
            title: Text('Home'),
            onTap: () {},
          ),
          ListTile(
            leading: Icon(Icons.explore),
            title: Text('Explore'),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}
```

### Step 6: Implement Data Displays

#### Card Pattern
```dart
class DataCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const DataCard({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: ElevationTokens.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(RadiusTokens.md),
      ),
      child: Padding(
        padding: EdgeInsets.all(Spacing.lg),
        child: Row(
          children: [
            Icon(
              icon,
              size: 24,
              color: context.primary,
            ),
            SizedBox(width: Spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.titleMedium,
                  ),
                  SizedBox(height: Spacing.xs),
                  Text(
                    subtitle,
                    style: context.bodySmall?.copyWith(
                      color: context.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

#### Table Pattern
```dart
class DataTableWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: [
            DataColumn(label: Text('Name')),
            DataColumn(label: Text('Status')),
            DataColumn(label: Text('Date')),
          ],
          rows: [
            DataRow(cells: [
              DataCell(Text('Item 1')),
              DataCell(
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: Spacing.sm,
                    vertical: Spacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: context.successContainer,
                    borderRadius: BorderRadius.circular(RadiusTokens.sm),
                  ),
                  child: Text(
                    'Active',
                    style: TextStyle(color: context.onSuccessContainer),
                  ),
                ),
              ),
              DataCell(Text('2024-01-15')),
            ]),
          ],
        ),
      ),
    );
  }
}
```

---

## 🔧 Advanced Patterns

### Custom Components with Design System

#### Create Reusable Components
```dart
class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;

  const PrimaryButton({
    required this.text,
    this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(
          horizontal: Spacing.lg,
          vertical: Spacing.md,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(RadiusTokens.md),
        ),
      ),
      child: isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(context.onPrimary),
            ),
          )
        : Text(text),
    );
  }
}
```

#### Error Handling
```dart
class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const ErrorView({
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(Spacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: context.error,
            ),
            SizedBox(height: Spacing.lg),
            Text(
              'Something went wrong',
              style: context.headlineSmall,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: Spacing.md),
            Text(
              message,
              style: context.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              SizedBox(height: Spacing.lg),
              PrimaryButton(
                text: 'Try Again',
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
```

### State Management Integration

#### With Riverpod
```dart
class MyFeaturePage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(myFeatureProvider);

    return MainLayout(
      child: state.when(
        loading: () => Center(child: CircularProgressIndicator()),
        error: (error, stack) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(myFeatureProvider),
        ),
        data: (data) => MyDataView(data: data),
      ),
    );
  }
}
```

---

## 📏 Layout Constraints Reference

### Content Types & Max Widths
```dart
enum ContentType {
  standard,     // 1200px - General pages
  reading,      // 720px  - Articles, documentation
  form,         // 600px  - Login, signup
  narrowForm,   // 400px  - OTP, quick inputs
  dashboard,    // 1400px - Data tables, analytics
  ultraWide,    // 1600px - Marketing pages
}
```

### Responsive Padding Scale
```dart
// Automatically adapts based on screen width
double getPaddingForWidth(double width) {
  if (width < 600) return 16.0;  // Mobile
  if (width < 840) return 24.0;  // Tablet
  if (width < 1600) return 32.0; // Desktop
  return 48.0;                   // Ultra-wide
}
```

---

## 🎯 Best Practices for AI Implementation

### ✅ Always Do
1. **Import design system**: `import 'design/design_system.dart'`
2. **Use context extensions**: `context.primary`, `context.isMobile`
3. **Apply global constraints**: Use `MainLayout` for page content
4. **Compose layouts**: `ResponsivePadding > CenteredContent > MaxWidthBox`
5. **Use semantic tokens**: `context.success`, `Spacing.lg`, `RadiusTokens.md`
6. **Handle responsiveness**: Check `context.isMobile` for layout decisions
7. **Follow spacing scale**: All spacing from `Spacing` tokens
8. **Use component patterns**: Follow established card/form/table patterns

### ❌ Never Do
1. **Hardcode colors**: Never `Colors.blue`, always `context.primary`
2. **Hardcode spacing**: Never `16.0`, always `Spacing.lg`
3. **Hardcode breakpoints**: Never `width < 600`, always `context.isMobile`
4. **Skip layout constraints**: Always wrap content appropriately
5. **Inline styles**: Never `TextStyle(fontSize: 24)`, use theme styles
6. **Raw Material widgets**: Use design system components when available

### 🔍 Quality Checklist
- [ ] All colors from design tokens or theme
- [ ] All spacing from `Spacing` tokens
- [ ] All layouts respect max-width constraints
- [ ] Responsive behavior tested on mobile/tablet/desktop
- [ ] Text scaling accessibility considered
- [ ] Touch targets meet 48px minimum
- [ ] Contrast ratios maintained
- [ ] No hardcoded magic numbers

---

## 🚀 Quick Start Template

```dart
import 'package:flutter/material.dart';
import 'design/design_system.dart';

class MyNewFeaturePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MainLayout(
      contentType: ContentType.standard,
      child: ResponsivePadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Page Title',
              style: context.headlineMedium,
            ),
            SizedBox(height: Spacing.lg),
            
            // Content goes here
            Card(
              elevation: ElevationTokens.card,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(RadiusTokens.md),
              ),
              child: Padding(
                padding: EdgeInsets.all(Spacing.lg),
                child: Text(
                  'Content',
                  style: context.bodyMedium,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

**This guide ensures consistent, accessible, and maintainable implementations across all domains.**</content>
<parameter name="filePath">C:\Users\franc\Desktop\TileStories_App\DESIGN_GUIDE.md