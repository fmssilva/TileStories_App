// =============================================================================
// TEST LOG FILTER UTILITY
// =============================================================================
// ignore_for_file: avoid_print
//
// Reads __out.txt and extracts only the important test lines to __out_fail.txt:
//   - [TEST] FAIL  lines   (steps the tester marked as failed)
//   - [TEST] !!!!! NOTE:   (notes typed into the floating checklist)
//
// Usage (from project root):
//   dart run lib/test_utils/filter_test_logs.dart
//
// Optional: pass custom input/output paths as arguments:
//   dart run lib/test_utils/filter_test_logs.dart __out.txt __out_fail.txt
// =============================================================================

import 'dart:io';

void main(List<String> args) {
  final inputPath = args.isNotEmpty ? args[0] : '__out.txt';
  final outputPath = args.length > 1 ? args[1] : '__out_fail.txt';

  final inputFile = File(inputPath);
  if (!inputFile.existsSync()) {
    print('ERROR: Input file not found: $inputPath');
    exit(1);
  }

  final lines = inputFile.readAsLinesSync();
  final filtered = <String>[];

  for (final line in lines) {
    // Keep FAIL lines, NOTE lines, Exception lines, and ERROR lines
    if (line.contains('[TEST] FAIL') ||
        line.contains('[TEST] !!!!! NOTE:') ||
        line.contains('EXCEPTION CAUGHT') ||
        line.contains('Another exception') ||
        line.contains('flutter: Error') ||
        line.contains('Assertion failed')) {
      filtered.add(line);
    }
  }

  if (filtered.isEmpty) {
    print('No failures or notes found in $inputPath');
    print('Writing empty output to $outputPath');
    File(outputPath).writeAsStringSync(
      '# No [TEST] FAIL or [TEST] !!!!! NOTE: lines found in $inputPath\n',
    );
  } else {
    final output = StringBuffer();
    output.writeln('# Filtered test failures and notes from $inputPath');
    output.writeln('# Generated: ${DateTime.now().toIso8601String()}');
    output.writeln('# Total lines: ${filtered.length}');
    output.writeln('');
    for (final line in filtered) {
      output.writeln(line);
    }
    File(outputPath).writeAsStringSync(output.toString());
    print('Filtered ${filtered.length} lines from $inputPath -> $outputPath');
  }
}
