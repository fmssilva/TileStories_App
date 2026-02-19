# 🌍 i18n (Internationalization) Guide

**TileStories Translation System - Portuguese & English**

---

## 🎯 CORE PRINCIPLES

### 1. Portuguese First, Always
```dart
// ✅ CORRECT
t(pt: 'Olá Mundo', en: 'Hello World')

// ❌ WRONG
t(en: 'Hello World', pt: 'Olá Mundo')
```

### 2. Inline Translations Only
NO external files (ARB, JSON). All translations live in code with `TranslatableString`.

### 3. ConsumerWidget Required
All widgets with translations MUST extend `ConsumerWidget` or `ConsumerStatefulWidget` to access `ref.tr()`.

---

## 📦 SYSTEM COMPONENTS

### File Structure
```
lib/utils/i18n/
├── models/
│   ├── language.dart              # Language enum (portuguese, english)
│   └── translatable_string.dart   # TranslatableString model + t() helper
├── providers/
│   └── language_provider.dart     # languageProvider (Riverpod)
├── utils/
│   └── language_storage.dart      # SharedPreferences persistence
├── extensions/
│   └── context_extensions.dart    # ref.tr(), ref.language
└── widgets/
    └── language_switcher.dart     # UI dropdown (🇵🇹/🇬🇧)
```

### Language Enum
```dart
// lib/utils/i18n/models/language.dart
enum Language {
  portuguese,  // Default
  english;
  
  String get emoji => this == portuguese ? '🇵🇹' : '🇬🇧';
  String get displayName => this == portuguese ? 'Português' : 'English';
}
```

### TranslatableString Model
```dart
// lib/utils/i18n/models/translatable_string.dart
@freezed
class TranslatableString with _$TranslatableString {
  const factory TranslatableString({
    required String pt,  // Portuguese text (ALWAYS required)
    required String en,  // English text (ALWAYS required)
  }) = _TranslatableString;
  
  // Translate based on current language
  String translate(Language lang) => 
      lang == Language.portuguese ? pt : en;
}

// Shorthand helper (use this for inline translations!)
TranslatableString t({required String pt, required String en}) =>
    TranslatableString(pt: pt, en: en);
```

---

## 🛠️ USAGE PATTERNS

### In UI - Simple Text
```dart
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Text(ref.tr(t(
      pt: 'Bem-vindo ao TileStories',
      en: 'Welcome to TileStories',
    )));
  }
}
```

### In UI - Multiple Texts
```dart
class WelcomeCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Column(
        children: [
          Text(ref.tr(t(pt: 'Título', en: 'Title'))),
          Text(ref.tr(t(pt: 'Descrição', en: 'Description'))),
          ElevatedButton(
            onPressed: () {},
            child: Text(ref.tr(t(pt: 'Começar', en: 'Start'))),
          ),
        ],
      ),
    );
  }
}
```

### In Models - Data Fields
```dart
@freezed
class POI with _$POI {
  const factory POI({
    required String id,
    required TranslatableString name,        // Building name (PT/EN)
    required TranslatableString description, // Description (PT/EN)
    required double x,
    required double y,
  }) = _POI;
  
  factory POI.fromJson(Map<String, dynamic> json) => _$POIFromJson(json);
}

// JSON structure
{
  "id": "poi_001",
  "name": {"pt": "Torre de Belém", "en": "Belém Tower"},
  "description": {"pt": "Descrição PT", "en": "Description EN"},
  "x": 0.5,
  "y": 0.3
}

// Usage in UI
Text(ref.tr(poi.name))
Text(ref.tr(poi.description))
```

### Reusable Constants (Domain-Specific)
```dart
// lib/domains/panorama/l10n/panorama_strings.dart
class PanoramaStrings {
  static final title = t(
    pt: 'Grande Panorama de Lisboa',
    en: 'Great Panorama of Lisbon',
  );
  
  static final searchPlaceholder = t(
    pt: 'Pesquisar POIs...',
    en: 'Search POIs...',
  );
  
  static final poisFound = t(
    pt: 'POIs encontrados',
    en: 'POIs found',
  );
}

// Usage
Text(ref.tr(PanoramaStrings.title))
TextField(
  decoration: InputDecoration(
    hintText: ref.tr(PanoramaStrings.searchPlaceholder),
  ),
)
```

---

## 🔄 LANGUAGE SWITCHING

### Provider
```dart
// lib/utils/i18n/providers/language_provider.dart
final languageProvider = StateNotifierProvider<LanguageNotifier, Language>(
  (ref) => LanguageNotifier(),
);

class LanguageNotifier extends StateNotifier<Language> {
  LanguageNotifier() : super(Language.portuguese) {
    _loadStoredLanguage(); // Auto-load from SharedPreferences
  }
  
  Future<void> setLanguage(Language language) async {
    state = language;
    await LanguageStorage.saveLanguage(language); // Persist
  }
}
```

### UI Component
```dart
// lib/utils/i18n/widgets/language_switcher.dart
class LanguageSwitcher extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLang = ref.watch(languageProvider);
    
    return PopupMenuButton<Language>(
      icon: Text(currentLang.emoji, style: TextStyle(fontSize: 24)),
      tooltip: ref.tr(t(pt: 'Mudar idioma', en: 'Change language')),
      onSelected: (lang) {
        ref.read(languageProvider.notifier).setLanguage(lang);
      },
      itemBuilder: (context) {
        return Language.values.map((lang) {
          final isSelected = lang == currentLang;
          return PopupMenuItem(
            value: lang,
            child: Row(
              children: [
                Text(lang.emoji),
                SizedBox(width: Sizes.sm),
                Text(lang.displayName),
                if (isSelected) ...[
                  Spacer(),
                  Icon(Icons.check, size: 16, color: Colors.green),
                ],
              ],
            ),
          );
        }).toList();
      },
    );
  }
}

// Add to AppBar
AppBar(
  title: Text(ref.tr(t(pt: 'TileStories', en: 'TileStories'))),
  actions: [
    LanguageSwitcher(), // Language dropdown
    IconButton(icon: Icon(Icons.settings), onPressed: () {}),
  ],
)
```

### Programmatic Change
```dart
// Set language
await ref.read(languageProvider.notifier).setLanguage(Language.english);

// Toggle
final current = ref.read(languageProvider);
final newLang = current == Language.portuguese 
    ? Language.english 
    : Language.portuguese;
await ref.read(languageProvider.notifier).setLanguage(newLang);
```

---

## ✅ WIDGET TYPES

### ConsumerWidget (Stateless)
```dart
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Text(ref.tr(t(pt: 'Olá', en: 'Hello')));
  }
}
```

### ConsumerStatefulWidget (Stateful)
```dart
class MyWidget extends ConsumerStatefulWidget {
  @override
  ConsumerState<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends ConsumerState<MyWidget> {
  String _input = '';
  
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(ref.tr(t(pt: 'Digite algo', en: 'Type something'))),
        TextField(
          onChanged: (value) => setState(() => _input = value),
          decoration: InputDecoration(
            labelText: ref.tr(t(pt: 'Entrada', en: 'Input')),
          ),
        ),
      ],
    );
  }
}
```

### ❌ StatelessWidget - DON'T USE
```dart
// ❌ WRONG - No access to ref!
class MyWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Text(ref.tr(t(pt: 'Olá', en: 'Hello'))); // ERROR: ref doesn't exist
  }
}
```

---

## 🎯 REQUIRED IMPORTS

```dart
// For ConsumerWidget
import 'package:flutter_riverpod/flutter_riverpod.dart';

// For t() helper
import 'package:tilestories_app/utils/i18n/models/translatable_string.dart';

// For ref.tr() extension
import 'package:tilestories_app/utils/i18n/extensions/context_extensions.dart';

// Full example
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tilestories_app/utils/i18n/models/translatable_string.dart';
import 'package:tilestories_app/utils/i18n/extensions/context_extensions.dart';

class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Text(ref.tr(t(pt: 'Texto', en: 'Text')));
  }
}
```

---

## 📋 CHECKLIST

### For Every New Feature
- [ ] All user-facing strings use `t(pt:, en:)`
- [ ] Portuguese text comes FIRST in every `t()`
- [ ] Widget extends `ConsumerWidget` or `ConsumerStatefulWidget`
- [ ] Import `translatable_string.dart` for `t()` helper
- [ ] Import `context_extensions.dart` for `ref.tr()`
- [ ] Test with PT and EN languages

### For New Domain
- [ ] Create `lib/domains/<domain>/l10n/<domain>_strings.dart` if needed
- [ ] Define reusable constants for domain-specific strings
- [ ] Export via domain barrel file

---

## 🚫 COMMON MISTAKES

### ❌ Wrong Widget Type
```dart
// BAD
class MyWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Text(ref.tr(t(pt: 'Olá', en: 'Hello'))); // ERROR!
  }
}

// GOOD
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Text(ref.tr(t(pt: 'Olá', en: 'Hello'))); // ✅
  }
}
```

### ❌ English First
```dart
// BAD
t(en: 'Hello', pt: 'Olá')

// GOOD
t(pt: 'Olá', en: 'Hello')
```

### ❌ Hardcoded Strings
```dart
// BAD
Text('Welcome to TileStories')

// GOOD
Text(ref.tr(t(pt: 'Bem-vindo ao TileStories', en: 'Welcome to TileStories')))
```

### ❌ Unnecessary Constants
```dart
// BAD - Over-engineering for one-time use
final greeting = t(pt: 'Olá', en: 'Hello');
return Text(ref.tr(greeting)); // Only used once!

// GOOD - Direct inline
return Text(ref.tr(t(pt: 'Olá', en: 'Hello')));

// GOOD - Constant when reused multiple times
final greeting = t(pt: 'Olá', en: 'Hello');
return Column(
  children: [
    Text(ref.tr(greeting)),        // Used here
    Tooltip(message: ref.tr(greeting), child: Icon(Icons.info)), // And here
  ],
);
```

---

**Remember:** PT first, ConsumerWidget always, inline translations with t(). Keep it simple! 🌍
