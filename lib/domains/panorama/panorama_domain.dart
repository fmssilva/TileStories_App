/// @index-util domain-barrel
/// @layer domains/panorama
/// @description Public API barrel file — single entry point for panorama domain
/// @exports models/poi, providers, pages, repository, AR controllers/providers/widgets
/// @pattern Domain-centric barrel: all public surface in one import
library;

// Models
export 'models/poi.dart';

// Providers
export 'providers/panorama_providers.dart';

// Pages
export 'pages/panorama_ar_page.dart';

// Repository
export 'repositories/pois_repository.dart';

// AR — state, providers, widgets
export 'ar/controllers/panorama_ar_state.dart';
export 'ar/controllers/panorama_ar_controller.dart';
export 'ar/providers/panorama_ar_providers.dart';
export 'ar/widgets/ar_mode_toggle.dart';
