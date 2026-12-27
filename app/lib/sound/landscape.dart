import 'package:empire_core/empire_core.dart';

import '../map/camera.dart';
import 'music.dart';

/// What the part of the map on screen sounds like.
Map<Track, double> landscape(MapCamera camera, PlayerView view) {
  final shares = camera.shares(
    (pos) => switch (view.terrain[pos]) {
      null => Track.fog,
      Terrain.sea => Track.sea,
      Terrain.land => switch (view.groundAt(pos)) {
        Ground.clear || Ground.hills || Ground.deep => Track.land,
        Ground.forest => Track.forest,
        Ground.river => Track.river,
        Ground.swamp => Track.swamp,
        Ground.desert => Track.desert,
        Ground.mountain || Ground.peak => Track.mountain,
      },
    },
  );
  // Rivers are narrow, but heard from afar.
  if (shares[Track.river] case final river?) shares[Track.river] = 3 * river;
  final all = shares.values.fold(0.0, (a, b) => a + b);
  return {for (final e in shares.entries) e.key: e.value / all};
}
