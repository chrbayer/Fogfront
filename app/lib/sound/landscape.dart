import 'dart:math' as math;

import 'package:empire_core/empire_core.dart';

import '../map/camera.dart';
import 'music.dart';

/// A single port or building site is heard as if it were as large as this many
/// fields, but all of them together never drown out the country around them.
const _loud = 10, _loudest = 0.4;

/// What the part of the map on screen sounds like.
Map<Track, double> landscape(MapCamera camera, PlayerView view) {
  final shares = camera.shares(
    (pos) => switch (view.terrain[pos]) {
      null => Track.fog,
      _ when view.groundAt(pos) == Ground.waste => Track.waste,
      Terrain.sea when view.groundAt(pos) == Ground.deep => Track.deep,
      Terrain.sea => Track.sea,
      Terrain.land => switch (view.groundAt(pos)) {
        Ground.clear || Ground.hills || Ground.deep => Track.land,
        Ground.forest => Track.forest,
        Ground.river => Track.river,
        Ground.swamp => Track.swamp,
        Ground.desert => Track.desert,
        Ground.mountain || Ground.peak => Track.mountain,
        Ground.waste => Track.waste,
      },
    },
  );
  // Rivers are narrow, but heard from afar.
  if (shares[Track.river] case final river?) shares[Track.river] = 3 * river;
  // A single crater is enough to notice that something is wrong.
  if (shares[Track.waste] case final waste?) {
    shares[Track.waste] = math.min(_loudest, _loud * waste);
  }
  final places = {
    for (final u in view.units.values) ...{
      if (u.flight != null) u.pos: Track.orbit,
      if (u.type == UnitType.port) u.pos: Track.port,
      if (u.type == UnitType.oilfield) u.pos: Track.oil,
      if (_works(view, u)) u.pos: Track.work,
    },
    // Only what is there now: an old sighting is just a memory.
    for (final pos in view.sky.keys) pos: Track.orbit,
    for (final pos in view.contacts)
      pos: ?switch (view.sightings[pos]!.type) {
        UnitType.port => Track.port,
        UnitType.oilfield => Track.oil,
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
