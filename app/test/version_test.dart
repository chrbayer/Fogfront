import 'dart:io';

import 'package:empire_app/version.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the version shown is the one of the package', () {
    final line = File('pubspec.yaml')
        .readAsLinesSync()
        .firstWhere((l) => l.startsWith('version:'));
    expect(line, startsWith('version: $appVersion+'));
  });

  test('the code follows from the version, so it always grows', () {
    final code = File('pubspec.yaml')
        .readAsLinesSync()
        .firstWhere((l) => l.startsWith('version:'))
        .split('+')
        .last;
    final [major, minor, patch] = appVersion.split('.').map(int.parse).toList();
    expect(int.parse(code), major * 10000 + minor * 100 + patch);
  });

  test('the app comes with the license of the source code', () {
    expect(
      File('assets/licenses/GPL-3.0.txt').readAsStringSync(),
      File('../LICENSE').readAsStringSync(),
    );
  });

  test('the store texts fit and tell about this version', () {
    final code = File('pubspec.yaml')
        .readAsLinesSync()
        .firstWhere((l) => l.startsWith('version:'))
        .split('+')
        .last;
    for (final language in ['en-US', 'de-DE']) {
      final folder = '../fastlane/metadata/android/$language';
      int length(String name) =>
          File('$folder/$name').readAsStringSync().trim().length;
      expect(length('title.txt'), inInclusiveRange(1, 30));
      expect(length('short_description.txt'), inInclusiveRange(1, 80));
      expect(length('full_description.txt'), inInclusiveRange(1, 4000));
      // One for each kind of processor, see build.gradle.kts.
      for (final abi in [1, 2, 3]) {
        expect(
          length('changelogs/$code$abi.txt'),
          inInclusiveRange(1, 500),
          reason: language,
        );
      }
    }
  });
}
