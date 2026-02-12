🌍 MULTILINGUAL SYSTEM FOR FLUTTER - DOMAIN-CENTRIC APPROACH
Based on your React inline translation system, I'll create a Flutter equivalent that keeps translations close to components, avoiding ARB files.

🎯 GOALS
✅ Translations inline with components (not separate files)
✅ Domain-centric - each domain manages its own strings
✅ Similar to your React useInlineTranslation hook
✅ Easy to add more languages later (ES, FR, etc.)
✅ Type-safe with Freezed
✅ Zero boilerplate during development

📦 NEW PACKAGES NEEDED
Add to pubspec.yaml:
yamldependencies:
  # Existing...
  flutter_riverpod: ^2.4.9
  freezed_annotation: ^2.4.1
  
  # NEW - for locale management
  shared_preferences: ^2.2.2  # Store selected language

dev_dependencies:
  # Existing...
  freezed: ^2.4.5
  build_runner: ^2.4.6
bashflutter pub get
```

---

## 🏗️ NEW FILE STRUCTURE
```
lib/
├── core/
│   └── i18n/                           # 🆕 NEW - Internationalization
│       ├── models/
│       │   └── translatable_string.dart
│       ├── providers/
│       │   └── language_provider.dart
│       ├── utils/
│       │   └── language_storage.dart
│       └── widgets/
│           └── language_switcher.dart
│
└── domains/
    └── panorama/
        ├── models/
        │   └── poi.dart                # MODIFY - use TranslatableString
        ├── l10n/                       # 🆕 OPTIONAL - domain-specific strings
        │   └── panorama_strings.dart
        └── ...

📝 STEP 1: CORE I18N SYSTEM
1.1 - Language Enum
Create lib/core/i18n/models/language.dart:
dartimport 'package:freezed_annotation/freezed_annotation.dart';

/// Supported languages
enum Language {
  @JsonValue('pt')
  portuguese('pt', 'Português', '🇵🇹'),
  
  @JsonValue('en')
  english('en', 'English', '🇬🇧'),
  
  // Future languages - just uncomment when ready:
  // @JsonValue('es')
  // spanish('es', 'Español', '🇪🇸'),
  // 
  // @JsonValue('fr')
  // french('fr', 'Français', '🇫🇷');

  const Language(this.code, this.displayName, this.flag);

  final String code;
  final String displayName;
  final String flag;

  /// Default language (Portuguese)
  static const Language defaultLanguage = Language.portuguese;

  /// Get language from code string
  static Language fromCode(String code) {
    return Language.values.firstWhere(
      (lang) => lang.code == code,
      orElse: () => defaultLanguage,
    );
  }
}

1.2 - TranslatableString (Your Inline Translation)
Create lib/core/i18n/models/translatable_string.dart:
dartimport 'package:freezed_annotation/freezed_annotation.dart';
import 'language.dart';

part 'translatable_string.freezed.dart';
part 'translatable_string.g.dart';

/// Represents a string with translations in multiple languages
/// 
/// Usage inline:
/// ```dart
/// final title = TranslatableString(
///   pt: 'Castelo de São Jorge',
///   en: 'St. George Castle',
/// );
/// ```
@freezed
class TranslatableString with _$TranslatableString {
  const factory TranslatableString({
    required String pt,
    required String en,
    
    // Future languages - add when needed:
    // String? es,
    // String? fr,
  }) = _TranslatableString;

  factory TranslatableString.fromJson(Map<String, dynamic> json) =>
      _$TranslatableStringFromJson(json);

  const TranslatableString._();

  /// Get translation for specific language
  String translate(Language language) {
    switch (language) {
      case Language.portuguese:
        return pt;
      case Language.english:
        return en;
      // Future:
      // case Language.spanish:
      //   return es ?? en; // Fallback to English
      // case Language.french:
      //   return fr ?? en;
    }
  }

  /// Shorthand for current language (use with provider)
  /// Extension method handles this - see below
}

/// Extension to get translated string easily
extension TranslatableStringX on TranslatableString {
  /// Get translation for given language
  String tr(Language language) => translate(language);
}
Generate code:
bashflutter pub run build_runner build --delete-conflicting-outputs

1.3 - Language Provider (Your Context)
Create lib/core/i18n/providers/language_provider.dart:
dartimport 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/language.dart';
import '../utils/language_storage.dart';

/// Current selected language provider
final languageProvider = StateNotifierProvider<LanguageNotifier, Language>((ref) {
  return LanguageNotifier();
});

class LanguageNotifier extends StateNotifier<Language> {
  LanguageNotifier() : super(Language.defaultLanguage) {
    _loadStoredLanguage();
  }

  /// Load language from storage
  Future<void> _loadStoredLanguage() async {
    final stored = await LanguageStorage.getLanguage();
    if (stored != null) {
      state = stored;
    }
  }

  /// Change language and persist
  Future<void> setLanguage(Language language) async {
    state = language;
    await LanguageStorage.saveLanguage(language);
  }

  /// Toggle between PT and EN (useful for quick switch)
  Future<void> toggleLanguage() async {
    final newLang = state == Language.portuguese 
        ? Language.english 
        : Language.portuguese;
    await setLanguage(newLang);
  }
}

1.4 - Storage Utility
Create lib/core/i18n/utils/language_storage.dart:
dartimport 'package:shared_preferences/shared_preferences.dart';
import '../models/language.dart';

class LanguageStorage {
  static const String _key = 'app_language';

  /// Get stored language
  static Future<Language?> getLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_key);
      if (code != null) {
        return Language.fromCode(code);
      }
    } catch (e) {
      print('Error loading language: $e');
    }
    return null;
  }

  /// Save language
  static Future<void> saveLanguage(Language language) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, language.code);
    } catch (e) {
      print('Error saving language: $e');
    }
  }
}

🎨 STEP 2: USAGE IN WIDGETS (Your useInlineTranslation)
2.1 - Extension for Easy Usage
Create lib/core/i18n/extensions/context_extensions.dart:
dartimport 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/language.dart';
import '../models/translatable_string.dart';
import '../providers/language_provider.dart';

/// Extension on BuildContext to get current language
extension I18nContext on BuildContext {
  /// Get current language (requires ProviderScope ancestor)
  Language get language {
    // This won't work in BuildContext, need WidgetRef
    throw UnimplementedError('Use tr() extension on TranslatableString with WidgetRef instead');
  }
}

/// Extension on WidgetRef to translate strings
extension I18nWidgetRef on WidgetRef {
  /// Get current language
  Language get language => watch(languageProvider);

  /// Translate a TranslatableString
  String tr(TranslatableString text) {
    return text.translate(language);
  }
}

/// Shorthand function for inline translations
/// Usage: t(pt: 'Olá', en: 'Hello')
TranslatableString t({
  required String pt,
  required String en,
  // Future:
  // String? es,
  // String? fr,
}) {
  return TranslatableString(
    pt: pt,
    en: en,
    // es: es,
    // fr: fr,
  );
}

2.2 - Usage in Components (Like Your React)
Example Widget:
dartimport 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grande_panorama/core/i18n/extensions/context_extensions.dart';
import 'package:grande_panorama/core/i18n/models/translatable_string.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ✅ INLINE translations - just like your React!
    return Scaffold(
      appBar: AppBar(
        // Direct inline
        title: Text(ref.tr(t(
          pt: 'Grande Panorama de Lisboa',
          en: 'Great Panorama of Lisbon',
        ))),
      ),
      body: Column(
        children: [
          // Another inline
          Text(
            ref.tr(t(
              pt: 'Bem-vindo ao museu',
              en: 'Welcome to the museum',
            )),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          
          // Button with inline translation
          ElevatedButton(
            onPressed: () {},
            child: Text(ref.tr(t(
              pt: 'Começar Exploração',
              en: 'Start Exploration',
            ))),
          ),
          
          // Conditional inline (store in variable due to hook rules)
          Builder(
            builder: (context) {
              final isPremium = true; // example condition
              final buttonText = isPremium
                  ? t(pt: 'Acesso Premium', en: 'Premium Access')
                  : t(pt: 'Acesso Básico', en: 'Basic Access');
              
              return ElevatedButton(
                onPressed: () {},
                child: Text(ref.tr(buttonText)),
              );
            },
          ),
        ],
      ),
    );
  }
}
Compare to your React:
tsx// Your React
<h1>{useInlineTranslation('Grande Panorama de Lisboa', 'Great Panorama of Lisbon')}</h1>

// Flutter equivalent
Text(ref.tr(t(pt: 'Grande Panorama de Lisboa', en: 'Great Panorama of Lisbon')))
Almost identical! 🎯

🏛️ STEP 3: UPDATE POI MODEL (Remove Duplication)
OLD Approach (Duplicated Fields):
dart// ❌ OLD - duplication
@freezed
class POI with _$POI {
  const factory POI({
    required String name,
    required String nameEn,
    required String description,
    required String descriptionEn,
    // ...
  }) = _POI;
}

NEW Approach (Single TranslatableString):
Modify lib/domains/panorama/models/poi.dart:
dartimport 'package:freezed_annotation/freezed_annotation.dart';
import '../../../core/i18n/models/translatable_string.dart';

part 'poi.freezed.dart';
part 'poi.g.dart';

@freezed
class POI with _$POI {
  const factory POI({
    required String id,
    
    // ✅ NEW - Single field with translations
    required TranslatableString name,
    
    required String category,
    required double x,
    required double y,
    
    // ✅ NEW - Single field
    required TranslatableString description,
    
    @JsonKey(name: 'survived1755') required bool survived1755,
  }) = _POI;

  factory POI.fromJson(Map<String, dynamic> json) => _$POIFromJson(json);
}
Generate:
bashflutter pub run build_runner build --delete-conflicting-outputs

JSON Format (Update assets/data/pois.json):
OLD:
json{
  "id": "1",
  "name": "Castelo de São Jorge",
  "nameEn": "St. George's Castle",
  "description": "Fortificação moura...",
  "descriptionEn": "Moorish fortification..."
}
NEW:
json{
  "id": "1",
  "name": {
    "pt": "Castelo de São Jorge",
    "en": "St. George's Castle"
  },
  "description": {
    "pt": "Fortificação moura do século XI, símbolo de Lisboa.",
    "en": "Moorish fortification from 11th century, symbol of Lisbon."
  },
  "category": "power",
  "x": 0.72,
  "y": 0.35,
  "survived1755": true
}
Full example pois.json:
json[
  {
    "id": "1",
    "name": {
      "pt": "Castelo de São Jorge",
      "en": "St. George's Castle"
    },
    "category": "power",
    "x": 0.72,
    "y": 0.35,
    "description": {
      "pt": "Fortificação moura do século XI, símbolo de Lisboa.",
      "en": "Moorish fortification from 11th century, symbol of Lisbon."
    },
    "survived1755": true
  },
  {
    "id": "2",
    "name": {
      "pt": "Sé de Lisboa",
      "en": "Lisbon Cathedral"
    },
    "category": "religious",
    "x": 0.68,
    "y": 0.42,
    "description": {
      "pt": "Catedral gótica de 1147, igreja mais antiga de Lisboa.",
      "en": "Gothic cathedral from 1147, oldest church in Lisbon."
    },
    "survived1755": true
  },
  {
    "id": "3",
    "name": {
      "pt": "Paço da Ribeira",
      "en": "Ribeira Palace"
    },
    "category": "power",
    "x": 0.50,
    "y": 0.60,
    "description": {
      "pt": "Palácio Real à beira-Tejo. Destruído no terramoto de 1755.",
      "en": "Royal Palace by the Tagus. Destroyed in 1755 earthquake."
    },
    "survived1755": false
  }
]

🎨 STEP 4: UPDATE WIDGETS TO USE TRANSLATIONS
4.1 - POI Marker (Display Name)
Modify lib/domains/panorama/widgets/poi_marker.dart:
dartimport 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/i18n/extensions/context_extensions.dart';
import '../models/poi.dart';

class POIMarker extends ConsumerWidget {  // ← Changed to ConsumerWidget
  final POI poi;
  final VoidCallback onTap;
  final bool isHighlighted;

  const POIMarker({
    Key? key,
    required this.poi,
    required this.onTap,
    this.isHighlighted = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {  // ← Added WidgetRef
    return GestureDetector(
      onTap: onTap,
      child: Tooltip(
        // ✅ Translated tooltip
        message: ref.tr(poi.name),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _getColor(),
            shape: BoxShape.circle,
            border: Border.all(
              color: isHighlighted ? Colors.yellow : Colors.white,
              width: isHighlighted ? 3 : 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: isHighlighted ? 12 : 8,
                spreadRadius: isHighlighted ? 3 : 2,
              ),
            ],
          ),
          child: Center(
            child: Text(
              _getCategoryIcon(poi.category),
              style: const TextStyle(fontSize: 20),
            ),
          ),
        ),
      ),
    );
  }

  Color _getColor() {
    if (isHighlighted) {
      return Colors.yellow.withOpacity(0.95);
    }
    return poi.survived1755 
        ? Colors.green.withOpacity(0.9)
        : Colors.red.withOpacity(0.9);
  }

  String _getCategoryIcon(String category) {
    switch (category) {
      case 'power':
        return '👑';
      case 'religious':
        return '⛪';
      case 'civil':
        return '🏛️';
      case 'maritime':
        return '⚓';
      default:
        return '📍';
    }
  }
}

4.2 - POI Info Sheet
Modify lib/domains/panorama/widgets/poi_info_sheet.dart:
dartimport 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/i18n/extensions/context_extensions.dart';
import '../models/poi.dart';

class POIInfoSheet extends ConsumerWidget {  // ← ConsumerWidget
  final POI poi;

  const POIInfoSheet({Key? key, required this.poi}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {  // ← WidgetRef
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Título - TRANSLATED
          Row(
            children: [
              Text(
                _getCategoryIcon(poi.category),
                style: const TextStyle(fontSize: 32),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  ref.tr(poi.name),  // ✅ Translated
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Status Badge - TRANSLATED
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: poi.survived1755 ? Colors.green[50] : Colors.red[50],
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: poi.survived1755 ? Colors.green : Colors.red,
              ),
            ),
            child: Text(
              poi.survived1755 
                  ? ref.tr(t(
                      pt: '✓ Sobreviveu ao Terramoto 1755',
                      en: '✓ Survived the 1755 Earthquake',
                    ))
                  : ref.tr(t(
                      pt: '✕ Destruído no Terramoto 1755',
                      en: '✕ Destroyed in 1755 Earthquake',
                    )),
              style: TextStyle(
                color: poi.survived1755 ? Colors.green[900] : Colors.red[900],
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Descrição - TRANSLATED
          Text(
            ref.tr(poi.description),  // ✅ Translated
            style: Theme.of(context).textTheme.bodyLarge,
          ),

          const SizedBox(height: 24),

          // Action buttons - TRANSLATED
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ActionButton(
                icon: Icons.info_outline,
                label: ref.tr(t(pt: 'Mais Info', en: 'More Info')),
                onTap: () {},
              ),
              _ActionButton(
                icon: Icons.map_outlined,
                label: ref.tr(t(pt: 'Ver no Mapa', en: 'View on Map')),
                onTap: () {},
              ),
              _ActionButton(
                icon: Icons.share_outlined,
                label: ref.tr(t(pt: 'Partilhar', en: 'Share')),
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getCategoryIcon(String category) {
    switch (category) {
      case 'power':
        return '👑';
      case 'religious':
        return '⛪';
      case 'civil':
        return '🏛️';
      case 'maritime':
        return '⚓';
      default:
        return '📍';
    }
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, size: 28, color: Theme.of(context).primaryColor),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

4.3 - Language Switcher Widget
Create lib/core/i18n/widgets/language_switcher.dart:
dartimport 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/language.dart';
import '../providers/language_provider.dart';

class LanguageSwitcher extends ConsumerWidget {
  const LanguageSwitcher({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLanguage = ref.watch(languageProvider);

    return PopupMenuButton<Language>(
      icon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            currentLanguage.flag,
            style: const TextStyle(fontSize: 20),
          ),
          const SizedBox(width: 4),
          Text(
            currentLanguage.code.toUpperCase(),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      onSelected: (Language language) {
        ref.read(languageProvider.notifier).setLanguage(language);
      },
      itemBuilder: (BuildContext context) {
        return Language.values.map((Language language) {
          return PopupMenuItem<Language>(
            value: language,
            child: Row(
              children: [
                Text(
                  language.flag,
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(width: 12),
                Text(language.displayName),
                if (language == currentLanguage)
                  const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Icon(Icons.check, size: 16, color: Colors.green),
                  ),
              ],
            ),
          );
        }).toList();
      },
    );
  }
}
Add to AppBar:
dart// In panorama_page.dart
AppBar(
  title: Text(ref.tr(t(
    pt: 'Grande Panorama de Lisboa',
    en: 'Great Panorama of Lisbon',
  ))),
  actions: [
    const LanguageSwitcher(),  // ✅ Language dropdown
    IconButton(
      icon: Icon(showPOIs ? Icons.visibility : Icons.visibility_off),
      onPressed: () {
        ref.read(showPOIsProvider.notifier).state = !showPOIs;
      },
    ),
  ],
),

🎯 STEP 5: DOMAIN-SPECIFIC STRINGS (OPTIONAL)
For reusable strings within a domain (like categories), create a domain strings file:
Create lib/domains/panorama/l10n/panorama_strings.dart:
dartimport '../../../core/i18n/models/translatable_string.dart';

/// Domain-specific translatable strings for Panorama
class PanoramaStrings {
  // Category names
  static final categoryPower = TranslatableString(
    pt: 'Poder',
    en: 'Power',
  );

  static final categoryReligious = TranslatableString(
    pt: 'Religioso',
    en: 'Religious',
  );

  static final categoryCivil = TranslatableString(
    pt: 'Civil',
    en: 'Civil',
  );

  static final categoryMaritime = TranslatableString(
    pt: 'Marítimo',
    en: 'Maritime',
  );

  /// Get category name by key
  static TranslatableString getCategoryName(String category) {
    switch (category) {
      case 'power':
        return categoryPower;
      case 'religious':
        return categoryReligious;
      case 'civil':
        return categoryCivil;
      case 'maritime':
        return categoryMaritime;
      default:
        return TranslatableString(pt: category, en: category);
    }
  }

  // Common UI strings
  static final showAll = TranslatableString(pt: 'Todas', en: 'All');
  static final filterBy = TranslatableString(pt: 'Filtrar por', en: 'Filter by');
  static final search = TranslatableString(pt: 'Pesquisar', en: 'Search');
  static final results = TranslatableString(pt: 'resultados', en: 'results');
}
Usage:
dart// In category_filter_chips.dart
Text(ref.tr(PanoramaStrings.filterBy))

Text(ref.tr(PanoramaStrings.getCategoryName(poi.category)))

📊 COMPARISON - REACT vs FLUTTER
React (Your System):
tsx// Context setup
<LanguageProvider>
  <App />
</LanguageProvider>

// Component
const title = useInlineTranslation('Título PT', 'Title EN');
return <h1>{title}</h1>;

// Or object syntax
const title = useInlineTranslation({ pt: 'Título', en: 'Title' });

Flutter (New System):
dart// Provider setup (in main.dart)
ProviderScope(
  child: MyApp(),
)

// Component
final title = t(pt: 'Título PT', en: 'Title EN');
return Text(ref.tr(title));

// Same result!
Almost identical API! ✅

🚀 STEP 6: ADDING MORE LANGUAGES (FUTURE)
When you want to add Spanish:
1. Update Language enum:
dartenum Language {
  portuguese('pt', 'Português', '🇵🇹'),
  english('en', 'English', '🇬🇧'),
  spanish('es', 'Español', '🇪🇸'),  // ← ADD
}
2. Update TranslatableString:
dart@freezed
class TranslatableString with _$TranslatableString {
  const factory TranslatableString({
    required String pt,
    required String en,
    String? es,  // ← ADD (optional for backward compatibility)
  }) = _TranslatableString;

  String translate(Language language) {
    switch (language) {
      case Language.portuguese:
        return pt;
      case Language.english:
        return en;
      case Language.spanish:
        return es ?? en;  // ← ADD (fallback to English if missing)
    }
  }
}
3. Update JSON:
json{
  "name": {
    "pt": "Castelo de São Jorge",
    "en": "St. George's Castle",
    "es": "Castillo de San Jorge"
  }
}
4. Update inline translations:
dart// Automatically gets Spanish option!
t(
  pt: 'Olá',
  en: 'Hello',
  es: 'Hola',  // ← Now available
)
```

**That's it!** No refactoring needed. 🎯

---

## ✅ MIGRATION CHECKLIST
```
□ Add shared_preferences dependency
□ Create core/i18n/ folder structure
□ Create Language enum
□ Create TranslatableString model
□ Create language_provider
□ Create language_storage utility
□ Create context_extensions (tr() function)
□ Update POI model (remove nameEn, descriptionEn)
□ Update pois.json (nested name/description objects)
□ Regenerate freezed code (build_runner)
□ Update all widgets to ConsumerWidget
□ Add ref.tr() to all POI name/description displays
□ Create LanguageSwitcher widget
□ Add LanguageSwitcher to AppBar
□ Test language switching
□ Create domain-specific strings (optional)
□ Update all inline UI text to use t() function

📝 USAGE PATTERNS SUMMARY
Pattern 1: Inline Simple Text
dart// ✅ BEST - Direct inline
Text(ref.tr(t(pt: 'Olá', en: 'Hello')))
Pattern 2: Reusable Variable
dart// ✅ GOOD - When used multiple times
final greeting = t(pt: 'Olá', en: 'Hello');
return Column(
  children: [
    Text(ref.tr(greeting)),
    Text(ref.tr(greeting)),
  ],
);
Pattern 3: Conditional
dart// ✅ REQUIRED - Store in variable for conditions
final message = condition
    ? t(pt: 'Sim', en: 'Yes')
    : t(pt: 'Não', en: 'No');
return Text(ref.tr(message));
Pattern 4: Models (POI data)
dart// ✅ Model already has TranslatableString
Text(ref.tr(poi.name))
Text(ref.tr(poi.description))
Pattern 5: Domain Strings
dart// ✅ For reusable domain-specific strings
Text(ref.tr(PanoramaStrings.filterBy))

🎯 BENEFITS OF THIS APPROACH
✅ Inline - Translations next to usage (like your React)
✅ Type-safe - Compile errors if missing translation
✅ Scalable - Easy to add languages
✅ Domain-centric - Each domain owns its strings
✅ Zero boilerplate - No ARB files, no code generation for strings
✅ Familiar - Almost identical to your React system
✅ Performance - Riverpod caches language state
✅ Storage - Persists user's language choice

🚫 ANTI-PATTERNS TO AVOID
dart// ❌ BAD - Creating constants for everything
const title = t(pt: 'Título', en: 'Title');
const subtitle = t(pt: 'Subtítulo', en: 'Subtitle');

// ✅ GOOD - Inline when possible
Text(ref.tr(t(pt: 'Título', en: 'Title')))
Text(ref.tr(t(pt: 'Subtítulo', en: 'Subtitle')))

// ❌ BAD - Separate translation files (defeats the purpose)
class AllTranslations {
  static final title = t(...);
  static final subtitle = t(...);
}

// ✅ GOOD - Domain-specific only when truly reused
class PanoramaStrings {
  static final search = t(pt: 'Pesquisar', en: 'Search');
  // Used 5+ times in panorama domain
}

This system gives you the exact same developer experience as your React inline translations, but in Flutter! 🎉
Ready to implement? Start with Step 1 (core i18n system), then migrate POI model, then update widgets. Should take 2-3 hours total.
