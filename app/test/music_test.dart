import 'dart:io';

import 'package:empire_app/frame.dart';
import 'package:empire_app/map/camera.dart';
import 'package:empire_app/settings.dart';
import 'package:empire_app/sound/landscape.dart';
import 'package:empire_app/sound/music.dart';
import 'package:empire_core/empire_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _Output implements MusicOutput {
  final log = <String>[];
  final volumes = <Track, double>{};
  bool others = false, fails = false;

  @override
  Future<void> play(Track track) async {
    if (fails) throw StateError('no sound card');
    log.add('play ${track.name}');
  }

  @override
  Future<void> stop(Track track) async {
    log.add('stop ${track.name} ${volumes.remove(track)}');
  }

  @override
  Future<void> setVolume(Track track, double volume) async =>
      volumes[track] = volume;
  @override
  Future<void> pause() async => log.add('pause');
  @override
  Future<void> resume() async => log.add('resume');
  @override
  Future<bool> othersPlay() async => others;
}

double _square(double? v) => (v ?? 0) * (v ?? 0);

void main() {
  late Music music;
  late _Output out;
  setUp(() {
    music = gameMusic();
    out = _Output();
  });
  tearDown(() => music.dispose());

  Future<void> fade(WidgetTester t) async {
    for (var i = 0; i < 80; i++) {
      await t.pump(const Duration(milliseconds: 40));
    }
  }

  double power() => out.volumes.values.fold(0, (sum, v) => sum + v * v);

  test('every track has its files', () {
    for (final track in Tracks.values) {
      for (final type in ['ogg', 'mp3']) {
        final path = 'assets/music/$type/${track.name}.$type';
        expect(File(path).existsSync(), isTrue, reason: path);
        expect(
          File('pubspec.yaml').readAsStringSync(),
          contains('assets/music/$type/'),
        );
      }
    }
  });

  testWidgets('goes back to the editor after trying out its map', (t) async {
    music.start(out);
    await fade(t);
    music.enterMap('editor');
    music.showScene('editor', {Tracks.sea: 1}, loudness: 0.5);
    await fade(t);
    expect(out.volumes.keys, [Tracks.sea]);
    expect(out.volumes[Tracks.sea], closeTo(0.5, 0.01));
    music.enterMap('game');
    music.showScene('game', {Tracks.forest: 1});
    await fade(t);
    expect(out.volumes.keys, [Tracks.forest]);
    expect(out.volumes[Tracks.forest], closeTo(1, 0.01));
    // The screen of the game is only gone once the editor is back.
    music.showScene('editor', {Tracks.land: 1}, loudness: 0.5);
    await fade(t);
    expect(out.volumes.keys, [Tracks.forest]);
    music.leaveMap('game');
    await fade(t);
    expect(out.volumes.keys, [Tracks.land]);
    expect(out.volumes[Tracks.land], closeTo(0.5, 0.01));
    music.leaveMap('editor');
    await fade(t);
    expect(out.volumes.keys, [Tracks.title]);
    // Too late: nobody is there any more.
    music.showScene('editor', {Tracks.land: 1});
    await fade(t);
    expect(out.volumes.keys, [Tracks.title]);
  });

  testWidgets('is softer while somebody reads', (t) async {
    music.start(out);
    await fade(t);
    expect(out.volumes[Tracks.title], closeTo(1, 0.01));
    music.beginReading();
    await fade(t);
    expect(out.volumes[Tracks.title], closeTo(0.5, 0.01));
    expect(out.log, ['play title']);
    music.endReading();
    await fade(t);
    expect(out.volumes[Tracks.title], closeTo(1, 0.01));
  });

  testWidgets('begins softly', (t) async {
    music.start(out);
    await t.pump(const Duration(milliseconds: 40));
    await t.pump(const Duration(milliseconds: 40));
    expect(out.log, ['play title']);
    expect(out.volumes[Tracks.title], lessThan(0.3));
    await fade(t);
    expect(out.volumes, {Tracks.title: 1});
  });

  testWidgets('the title gives way to what the map shows', (t) async {
    music.start(out);
    await fade(t);
    music.enterMap(1);
    music.showScene(1, {Tracks.sea: 0.5, Tracks.land: 0.5});
    for (var i = 0; i < 70; i++) {
      await t.pump(const Duration(milliseconds: 40));
      // As loud as before all the time, and without a jump.
      expect(power(), closeTo(1, 1e-6));
    }
    expect(out.volumes.keys, {Tracks.sea, Tracks.land});
    expect(out.volumes[Tracks.sea], closeTo(0.707, 0.001));
    // Small movements of the map change nothing.
    final before = out.log.length;
    music.showScene(1, {Tracks.sea: 0.49, Tracks.land: 0.51});
    await fade(t);
    expect(out.log, hasLength(before));
    music.showScene(1, {Tracks.sea: 0.2, Tracks.fog: 0.8});
    await t.pump();
    for (var i = 0; i < 70; i++) {
      final before = {...out.volumes};
      await t.pump(const Duration(milliseconds: 40));
      expect(power(), closeTo(1, 1e-6));
      for (final MapEntry(:key, :value) in out.volumes.entries) {
        expect((value * value - _square(before[key])).abs(), lessThan(0.021));
      }
    }
    music.showScene(1, {Tracks.fog: 1});
    await fade(t);
    expect(out.volumes, {Tracks.fog: 1});
    // The device is passed on.
    music.showScene(1, const {});
    await fade(t);
    expect(out.volumes, isEmpty);
    music.leaveMap(1);
    await fade(t);
    expect(out.volumes, {Tracks.title: 1});
    expect(out.log.last, 'play title');
  });

  testWidgets('a game left at once does not end the title', (t) async {
    music.start(out);
    await fade(t);
    music.enterMap(1);
    await t.pump(const Duration(milliseconds: 300));
    music.leaveMap(1);
    await fade(t);
    expect(out.log, ['play title']);
    expect(out.volumes, {Tracks.title: 1});
  });

  testWidgets('follows the volume at once', (t) async {
    addTearDown(() => settings.setLevel(Volume.music, 1));
    music.start(out);
    await fade(t);
    settings.setLevel(Volume.music, 0.5);
    await t.pump();
    expect(out.volumes, {Tracks.title: 0.25});
    settings.setLevel(Volume.ambience, 0.5);
    await fade(t);
    expect(out.volumes, {Tracks.title: 0.25});
    expect(out.log, ['play title']);
    settings.setLevel(Volume.ambience, 1);
  });

  testWidgets('pauses in the background', (t) async {
    music.start(out);
    await fade(t);
    music.didChangeAppLifecycleState(AppLifecycleState.inactive);
    await fade(t);
    expect(out.log, ['play title']);
    music.didChangeAppLifecycleState(AppLifecycleState.hidden);
    await fade(t);
    music.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await fade(t);
    expect(out.log, ['play title', 'pause', 'resume']);
    expect(out.volumes, {Tracks.title: 1});
  });

  testWidgets('the switches end it at once', (t) async {
    music.start(out);
    await fade(t);
    settings.toggle(Setting.music);
    await t.pump();
    expect(out.log, ['play title', 'stop title 1.0']);
    settings.toggle(Setting.music);
    await fade(t);
    settings.toggle(Setting.sound);
    await t.pump();
    expect(out.log.last, 'stop title 1.0');
    settings.toggle(Setting.sound);
    await fade(t);

    music.enterMap(1);
    music.showScene(1, {Tracks.land: 1});
    await fade(t);
    settings.toggle(Setting.ambience);
    await t.pump();
    expect(out.log.last, 'stop land 1.0');
    await fade(t);
    expect(out.volumes, isEmpty);
    settings.toggle(Setting.ambience);
    await fade(t);
    expect(out.volumes, {Tracks.land: 1});
  });

  testWidgets('stays silent while another app plays', (t) async {
    out.others = true;
    music.start(out);
    await fade(t);
    await t.pump(const Duration(seconds: 4));
    music.enterMap(1);
    music.showScene(1, {Tracks.sea: 1});
    await fade(t);
    await t.pump(const Duration(seconds: 4));
    expect(out.log, isEmpty);
    out.others = false;
    music.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await fade(t);
    expect(out.log, ['play sea']);
  });

  testWidgets('a device without sound disturbs nothing', (t) async {
    out.fails = true;
    music.start(out);
    await t.pump();
    expect(out.log, isEmpty);
    expect(t.takeException(), isNull);
  });

  test('the camera knows what it shows', () {
    const grid = Grid(20, 20);
    final camera = MapCamera(grid)..resize(const Size(400, 400));
    Terrain? at(int pos) => grid.x(pos) < 10
        ? Terrain.sea
        : grid.y(pos) < 10
        ? Terrain.land
        : null;
    camera.zoom(0.01, Offset.zero);
    camera.moveTo(const Offset(10, 10));
    expect(camera.shares(at), {
      Terrain.sea: 0.5,
      Terrain.land: 0.25,
      null: 0.25,
    });
    camera
      ..zoom(4, const Offset(200, 200))
      ..moveTo(const Offset(4, 4));
    expect(camera.shares(at), {Terrain.sea: 1});
  });

  test('every kind of ground has its sound, rivers above all', () {
    final state = newGame(
      const GameConfig(
        seed: 12,
        width: 40,
        height: 30,
        landPercent: 50,
        rules: RuleSet.advanced,
        sight: Sight.map,
      ),
    );
    final view = viewFor(state, 0);
    final camera = MapCamera(view.grid)..resize(const Size(400, 300));
    camera
      ..zoom(0.01, Offset.zero)
      ..moveTo(const Offset(20, 15));
    final heard = landscape(camera, view);
    expect(heard.keys.toSet(), {
      for (final t in Tracks.values)
        if (!const {
          Tracks.title,
          Tracks.fog,
          Tracks.deep,
          Tracks.port,
          Tracks.work,
          Tracks.waste,
          Tracks.orbit,
          Tracks.oil,
        }.contains(t))
          t,
    });
    expect(heard.values.fold(0.0, (a, b) => a + b), closeTo(1, 1e-9));
    int count(Ground g) => state.ground.where((x) => x == g).length;
    expect(
      heard[Tracks.river]! / heard[Tracks.swamp]!,
      closeTo(3 * count(Ground.river) / count(Ground.swamp), 1e-6),
    );
    // Without ground there is only one kind of land.
    final plain = viewFor(
      newGame(const GameConfig(seed: 12, width: 40, height: 30)),
      0,
    );
    expect(
      landscape(
        camera,
        plain,
      ).keys.toSet().difference({Tracks.sea, Tracks.land, Tracks.fog}),
      isEmpty,
    );
  });

  test('deep water, ports and building sites are heard', () {
    final state = newGame(
      const GameConfig(
        seed: 12,
        width: 40,
        height: 30,
        landPercent: 30,
        rules: RuleSet.fullExpert,
        sight: Sight.map,
      ),
    );
    final home = state.cities.values.firstWhere((c) => c.owner == 0).pos;
    final site = state.grid
        .neighbors(home)
        .firstWhere(
          (p) =>
              state.terrain[p] == Terrain.land && !state.cities.containsKey(p),
        );
    Unit put(int id, UnitType type) => state.units[id] = Unit(
      id: id,
      owner: 0,
      type: type,
      pos: site,
      hp: 1,
      movesLeft: 1,
    );
    final camera = MapCamera(state.grid)..resize(const Size(400, 300));
    Map<Track, double> hear() => landscape(camera, viewFor(state, 0));
    void seeAll() => camera
      ..zoom(0.01, Offset.zero)
      ..moveTo(const Offset(20, 15));
    seeAll();
    expect(hear().keys, contains(Tracks.deep));

    camera
      ..zoom(4, const Offset(200, 150))
      ..moveTo(camera.centerOf(site));
    final engineer = put(1000, UnitType.engineer);
    expect(hear().keys, isNot(contains(Tracks.work)));
    engineer.order = const Construct(Work.road);
    final heard = hear();
    expect(heard[Tracks.work], inInclusiveRange(0.04, 0.4));
    expect(heard.values.fold(0.0, (a, b) => a + b), closeTo(1, 1e-9));
    state.units.clear();
    put(1000, UnitType.port);
    expect(hear().keys, contains(Tracks.port));
    expect(hear().keys, isNot(contains(Tracks.work)));
    // With the whole world in view nothing of it is left.
    seeAll();
    expect(hear()[Tracks.port], lessThan(0.03));
  });
}
