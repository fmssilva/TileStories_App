/// @index-util domain-barrel
/// @layer domains/panorama
/// @description Public API barrel file exporting all panorama domain components
/// @exports models/poi, providers/panorama_providers, widgets (marker, info sheet, viewer), pages/panorama_page, repositories/pois_repository
/// @pattern Domain-centric barrel export - single entry point for domain access
/// @domain-usage Import this file to access entire panorama domain from outside
///
/// Public API for Panorama domain
library;

// Models
export 'models/poi.dart';

// Providers
export 'providers/panorama_providers.dart';

// Widgets
export 'widgets/poi_marker.dart';
export 'widgets/poi_info_sheet.dart';
export 'widgets/panorama_with_pois.dart';

// Pages
export 'pages/panorama_page.dart';

// Repository
export 'repositories/pois_repository.dart';
