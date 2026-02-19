import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../i18n/extensions/context_extensions.dart';
import '../models/poi.dart';

/// @index-widget panorama-marker
/// @layer domains/panorama
/// @description Interactive circular marker positioned on panorama image (color-coded by 1755 earthquake survival)
/// @ui-type ConsumerWidget (GestureDetector + Tooltip + Container)
/// @visual-logic Green = survived 1755, Red = destroyed, category emoji icon (👑⛪🏛️⚓📍)
/// @interactions onTap -> opens bottom sheet, tooltip shows translated building name
/// @depends-on domains/panorama/models/poi, core/i18n/extensions/context_extensions
/// @domain-usage Rendered by PanoramaWithPOIs for each visible POI
///
/// Circular marker displayed over buildings in the panorama
/// Color coded: green = survived 1755 earthquake, red = destroyed
/// Changed to ConsumerWidget to access current language via ref
class POIMarker extends ConsumerWidget {
  final POI poi;
  final VoidCallback onTap;

  const POIMarker({
    super.key,
    required this.poi,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ref parameter gives access to Riverpod providers
    return GestureDetector(
      onTap: onTap,
      child: Tooltip(
        // Tooltip shows translated building name on hover/long-press
        message: ref.tr(poi.name), // ref.tr() translates to current language
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            // Green if survived, red if destroyed
            color: poi.survived1755
                ? Colors.green.withAlpha((255 * 0.9).round())
                : Colors.red.withAlpha((255 * 0.9).round()),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha((255 * 0.3).round()),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Center(
            // Display category icon (crown, church, anchor, etc.)
            child: Text(
              _getCategoryIcon(poi.category),
              style: const TextStyle(fontSize: 20),
            ),
          ),
        ),
      ),
    );
  }

  /// Maps category string to emoji icon
  String _getCategoryIcon(String category) {
    switch (category) {
      case 'power':
        return '👑'; // Crown for palaces/castles
      case 'religious':
        return '⛪'; // Church for religious buildings
      case 'civil':
        return '🏛️'; // Building for civil structures
      case 'maritime':
        return '⚓'; // Anchor for port-related buildings
      default:
        return '📍'; // Generic pin
    }
  }
}
