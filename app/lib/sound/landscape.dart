import 'dart:math' as math;

import 'package:empire_core/empire_core.dart';

import '../map/camera.dart';
import 'music.dart';

/// A single port or building site is heard as if it were as large as this many
/// fields, but all of them together never drown out the country around them.
const _loud = 10, _loudest = 0.4;

/// What the part of the map on screen sounds like.
Map<Tracks, double> landscape(MapCamera camera, PlayerView view) {
  final shares = camera.shares(
    (pos) => switch (view.terrain[pos]) {
      null => Tracks.fog,
      _ when view.groundAt(pos) == Ground.waste => Tracks.waste,
      Terrain.sea when view.groundAt(pos) == Ground.deep => Tracks.deep,
      Terrain.sea => Tracks.sea,
      Terrain.land => switch (view.groundAt(pos)) {
        Ground.clear || Ground.hills || Ground.deep => Tracks.land,
        Ground.forest => Tracks.forest,
        Ground.river => Tracks.river,
        Ground.swamp => Tracks.swamp,
        Ground.desert => Tracks.desert,
        Ground.mountain || Ground.peak => Tracks.mountain,
        Ground.waste => Tracks.waste,
      },
    },
  );
  // Rivers are narrow, but heard from afar.
  if (shares[Tracks.river] case final river?) shares[Tracks.river] = 3 * river;
  // A single crater is enough to notice that something is wrong.
  if (shares[Tracks.waste] case final waste?) {
    shares[Tracks.waste] = math.min(_loudest, _loud * waste);
  }
  final places = {
    for (final u in view.units.values) ...{
      if (u.flight != null) u.pos: Tracks.orbit,
      if (u.type == UnitType.port) u.pos: Tracks.port,
      if (u.type == UnitType.oilfield) u.pos: Tracks.oil,
      if (_works(view, u)) u.pos: Tracks.work,
    },
    // Only what is there now: an old sighting is just a memory.
    for (final pos in view.sky.keys) pos: Tracks.orbit,
    for (final pos in view.contacts)
      pos: ?switch (view.sightings[pos]!.type) {
        UnitType.port => Tracks.port,
        UnitType.oilfield => Tracks.oil,
        _ => null,
      },
  };
  if (places.isNotEmpty) {
    final heard = camera.shares((pos) => places[pos])..remove(null);
    for (final MapEntry(key: track!, value: share) in heard.entries) {
      shares[track] = math.min(_loudest, _loud * share);
    }
  }
  final all = shares.values.fold(0.0, (a, b) => a + b);
  return {for (final e in shares.entries) e.key: e.value / all};
}

/// Whether somebody is building there at the moment.
bool _works(PlayerView view, Unit u) => switch (u.order) {
  Construct() => true,
  RoadTo() => view.turnsForWork(u, Work.road) != null,
  _ => false,
};
