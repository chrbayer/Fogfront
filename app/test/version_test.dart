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
}
