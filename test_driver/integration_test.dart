// =============================================================================
// INTEGRATION TEST DRIVER
// =============================================================================
//
// Required by `flutter drive` to run integration_test/ suites on Chrome or
// physical devices.
//
// Usage:
//   flutter drive \
//     --driver=test_driver/integration_test.dart \
//     --target=integration_test/panorama_ar_test.dart \
//     -d chrome
//
// This file just calls the integration_test binding entrypoint.
// No test logic lives here — all scenarios are in integration_test/*.dart.
// =============================================================================

import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver();
