import 'dart:async';

import 'package:flutter/foundation.dart';

import 'guide.dart';
import 'save_store.dart';

/// What the player has learned in guided games on this device, so that the
/// next one only tells what is new.
final knownLessons = KnownLessons();

class KnownLessons {
  static const _key = 'guide.known';

  TextStorage? _storage;
  final Set<Lesson> _known = {};

  Set<Lesson> get all => {..._known};

  /// Forgets everything, so that all hints are shown again.
  void clear() {
    if (_known.isEmpty) return;
    _known.clear();
    _save();
  }

  Future<void> start(TextStorage storage) async {
    _storage = storage;
    try {
      final names = (await storage.read(_key) ?? '').split(' ').toSet();
      _known.addAll(Lesson.values.where((l) => names.contains(l.name)));
    } on Object catch (e) {
      debugPrint('Lessons not readable: $e');
    }
  }

  void addAll(Iterable<Lesson> lessons) {
    final before = _known.length;
    _known.addAll(lessons);
    if (_known.length != before) _save();
  }

  void _save() {
    final text = _known.map((l) => l.name).join(' ');
    unawaited(_storage?.write(_key, text).catchError((_) {}));
  }
}
