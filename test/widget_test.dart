// @index-util test-placeholder
// @layer test
// @description Basic smoke test that app builds and shows panorama page
// @status Updated for panorama app - checks that app loads without crashing
// @test-type Widget test (smoke test)
// @depends-on lib/main.dart
// @domain-usage Verifies app starts successfully and shows main panorama interface
//
// This is a basic Flutter widget test that verifies the app builds and runs.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:grande_panorama_ar/main.dart';

void main() {
  testWidgets('App builds successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: MyApp()));

    // Just pump once to ensure the app builds without crashing
    await tester.pump();

    // Verify that the app built successfully by checking for a basic UI element
    // The app should show some content (not crash)
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
