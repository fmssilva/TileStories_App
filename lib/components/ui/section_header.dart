import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grande_panorama_ar/design/design_system.dart';
import 'package:grande_panorama_ar/utils/i18n/extensions/context_extensions.dart';
import 'package:grande_panorama_ar/utils/i18n/models/translatable_string.dart';

/// A titled section divider with an optional trailing action widget.
///
/// Used to organize content into named sections within cards and sheets.
/// The title is automatically translated to the current [languageProvider] language
/// via [ref.tr].
///
/// ## Usage
/// ```dart
/// SectionHeader(
///   title: t(pt: 'Detalhes', en: 'Details'),
///   action: TextButton(
///     onPressed: ...,
///     child: Text(ref.tr(t(pt: 'Ver tudo', en: 'See all'))),
///   ),
/// )
/// ```
class SectionHeader extends ConsumerWidget {
  const SectionHeader({required this.title, this.action, super.key});

  /// Section title — translated via [ref.tr] automatically.
  final TranslatableString title;

  /// Optional trailing widget (e.g. `TextButton` "Ver tudo").
  final Widget? action;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.md, bottom: Spacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              ref.tr(title),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: context.onSurfaceVariant,
                letterSpacing: 0.8,
              ),
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}
