import 'ruleset.dart';

/// What engineers can do to the field they stand on.
enum Work {
  road,
  mine,
  clearMine,
  airbase,
  port,
  fort;

  /// The building that stands there afterwards.
  UnitType? get building => switch (this) {
    airbase => UnitType.airbase,
    port => UnitType.port,
    fort => UnitType.fort,
    _ => null,
  };
}
