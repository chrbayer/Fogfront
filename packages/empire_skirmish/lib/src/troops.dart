/// What a field is. Cities, barracks and headquarters can be taken.
enum Field {
  plain(1, 1, 1, 1, 2),
  road(0, 1, 1, 1, 1),
  forest(2, 1, 1, 2, 3),
  hills(2, 1, 1, 2, 3),
  mountain(4, 2, 1, 0, 0),
  river(0, 2, 1, 0, 0),
  sea(0, 0, 0, 0, 0),
  city(3, 1, 1, 1, 1),
  barracks(3, 1, 1, 1, 1),
  headquarters(4, 1, 1, 1, 1);

  const Field(this.cover, this._foot, this._boots, this._tracks, this._wheels);

  /// Each step takes a tenth off the damage at full strength.
  final int cover;
  final int _foot, _boots, _tracks, _wheels;

  bool get canBeTaken => index >= city.index;

  /// Movement to enter it. Null if there is no way.
  int? costFor(Gait gait) {
    final cost = switch (gait) {
      Gait.foot => _foot,
      Gait.boots => _boots,
      Gait.tracks => _tracks,
      Gait.wheels => _wheels,
    };
    return cost == 0 ? null : cost;
  }
}

enum Gait { foot, boots, tracks, wheels }

/// How well somebody is protected.
enum Armor { none, light, medium, heavy }

/// What somebody fights with, and its damage in percent against each [Armor].
enum Weapon {
  none(0, 0, 0, 0),
  rifle(55, 18, 5, 2),
  machineGun(70, 40, 8, 4),
  rocket(50, 85, 60, 35),
  cannon(65, 80, 55, 25),
  heavyCannon(85, 95, 80, 55),
  howitzer(80, 75, 60, 42),
  salvo(90, 88, 78, 62);

  const Weapon(this._none, this._light, this._medium, this._heavy);
  final int _none, _light, _medium, _heavy;

  int against(Armor armor) => switch (armor) {
    Armor.none => _none,
    Armor.light => _light,
    Armor.medium => _medium,
    Armor.heavy => _heavy,
  };
}

enum TroopType {
  infantry(10, 3, 2, Gait.foot, Armor.none, Weapon.rifle),
  antiTank(30, 2, 2, Gait.boots, Armor.none, Weapon.rocket),
  scout(40, 7, 5, Gait.wheels, Armor.light, Weapon.machineGun),
  truck(30, 6, 1, Gait.wheels, Armor.light, Weapon.none),
  tank(70, 6, 3, Gait.tracks, Armor.medium, Weapon.cannon),
  heavyTank(150, 5, 2, Gait.tracks, Armor.heavy, Weapon.heavyCannon),
  artillery(60, 5, 1, Gait.tracks, Armor.light, Weapon.howitzer, 2, 3),
  rockets(140, 5, 1, Gait.wheels, Armor.light, Weapon.salvo, 3, 5);

  const TroopType(
    this.price,
    this.speed,
    this.sight,
    this.gait,
    this.armor,
    this.weapon, [
    this.nearest = 1,
    this.farthest = 1,
  ]);

  final int price, speed, sight;
  final Gait gait;
  final Armor armor;
  final Weapon weapon;

  /// How far away a target can be.
  final int nearest, farthest;

  bool get isOnFoot => gait == Gait.foot || gait == Gait.boots;

  /// Fires from afar, but not after moving, and never back.
  bool get isIndirect => farthest > 1;
  bool get fights => weapon != Weapon.none;
  bool get carries => this == truck;
}
