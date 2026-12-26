import 'dart:io';

import 'package:empire_app/settings.dart';
import 'package:empire_app/sound/music.dart';
import 'package:empire_app/sound/sounds.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _Output implements MusicOutput {
  final log = <String>[];
  double volume = 1;
  bool others = false, fails = false;

  @override
  Future<void> play() async {
    if (fails) throw StateError('no sound card');
    log.add('play');
  }

  @override
  Future<void> pause() async => log.add('pause');
  @override
  Future<void> resume() async => log.add('resume');
  @override
  Future<void> stop() async => log.add('stop $volume');
  @override
  Future<void> setVolume(double v) async => volume = v;
  @override
  Future<bool> othersPlay() async => others;
}

void main() {
  late Music music;
  late _Output out;
  setUp(() {
    music = Music();
    out = _Output();
  });
  tearDown(() => music.dispose());

  Future<void> fade(WidgetTester t) async {
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  test('the piece is there', () {
    for (final type in ['ogg', 'mp3']) {
      expect(File('assets/music/title.$type').existsSync(), isTrue);
    }
  });

  testWidgets('begins softly', (t) async {
    music.start(out);
    await t.pump(const Duration(milliseconds: 500));
    expect(out.log, ['play']);
    expect(out.volume, inExclusiveRange(0, 1));
    await fade(t);
    expect(out.volume, 1);
  });

  testWidgets('fades out for a game and starts over afterwards', (t) async {
    music.start(out);
    await fade(t);
    expect(out.log, ['play']);
    music.enterGame();
    await t.pump(const Duration(milliseconds: 500));
    expect(out.volume, inExclusiveRange(0, 1));
    await fade(t);
    expect(out.log, ['play', 'stop 0.0']);
    music.leaveGame();
    await fade(t);
    expect(out.log.last, 'play');
    expect(out.volume, 1);
  });

  testWidgets('a game left at once does not end it', (t) async {
    music.start(out);
    await fade(t);
    music.enterGame();
    await t.pump(const Duration(milliseconds: 100));
    music.leaveGame();
    await fade(t);
    expect(out.log, ['play']);
    expect(out.volume, 1);
  });

  testWidgets('pauses in the background', (t) async {
    music.start(out);
    await fade(t);
    music.didChangeAppLifecycleState(AppLifecycleState.inactive);
    await fade(t);
    expect(out.log, ['play']);
    music.didChangeAppLifecycleState(AppLifecycleState.hidden);
    await fade(t);
    music.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await fade(t);
    expect(out.log, ['play', 'pause', 'resume']);
  });

  testWidgets('both switches end it at once', (t) async {
    music.start(out);
    await fade(t);
    settings.toggle(Setting.music);
    await fade(t);
    expect(out.log, ['play', 'stop 1.0']);
    settings.toggle(Setting.music);
    await fade(t);
    sounds.toggle();
    await fade(t);
    expect(out.log, ['play', 'stop 1.0', 'play', 'stop 1.0']);
    sounds.toggle();
    await fade(t);
  });

  testWidgets('stays silent while another app plays', (t) async {
    out.others = true;
    music.start(out);
    await fade(t);
    await t.pump(const Duration(seconds: 4));
    expect(out.log, isEmpty);
    out.others = false;
    music.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await fade(t);
    expect(out.log, ['play']);
  });

  testWidgets('a device without sound disturbs nothing', (t) async {
    out.fails = true;
    music.start(out);
    await fade(t);
    expect(out.log, isEmpty);
    expect(t.takeException(), isNull);
  });
}
