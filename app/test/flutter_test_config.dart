import 'dart:async';

import 'package:empire_app/settings.dart';
import 'package:turn_frame_app/testing.dart';

/// As after the first start of the app.
Future<void> testExecutable(FutureOr<void> Function() tests) async {
  settings = AppSettings(MemoryStorage());
  await tests();
}
