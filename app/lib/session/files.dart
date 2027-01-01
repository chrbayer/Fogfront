import 'package:flutter/services.dart';

/// Opens the menu of Android for passing on [text] to another app. Tests
/// replace it.
Future<void> Function(String text) shareText = _share;

Future<void> _share(String text) =>
    const MethodChannel('fogfront/files').invokeMethod<void>('share', text);
