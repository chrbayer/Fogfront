import 'dart:math';

import 'package:empire_core/empire_core.dart';

import 'campaign.dart';
import 'workshop.dart';

enum PictureTime { dawn, day, dusk, night }

enum PicturePlace {
  sea,
  coast,
  plains,
  forest,
  mountains,
  winter,
  desert,
  town,
}

enum PictureSky { clear, clouds, fog, rain, snow }

/// What else can be seen.
enum PictureExtra { smoke, blast, lights, birds, planes, fort, derrick, flag }

/// Describes a picture of a mission, painted from the same pieces as those of
/// the game. A few words are enough, so it fits into every file and code.
class Picture {
  const Picture({
    this.time = PictureTime.day,
    this.place = PicturePlace.coast,
    this.sky = PictureSky.clear,
    this.extras = const {},
    this.front,
    this.back,
    this.seed = 1,
    this.like,
  });

  Picture.fromJson(Map<String, dynamic> j)
    : time = PictureTime.values.byName(j['time'] as String),
      place = PicturePlace.values.byName(j['place'] as String),
      sky = PictureSky.values.byName(j['sky'] as String),
      extras = {
        for (final e in j['extras'] as List)
          PictureExtra.values.byName(e as String),
      },
      front = UnitType.values.asNameMap()[j['front']],
      back = UnitType.values.asNameMap()[j['back']],
      seed = j['seed'] as int,
      like = MissionId.values.asNameMap()[j['like']];

  final PictureTime time;
  final PicturePlace place;
  final PictureSky sky;
  final Set<PictureExtra> extras;

  /// The unit in front, facing right, and the one it has to do with.
  final UnitType? front;
  final UnitType? back;

  /// Decides on the shape of hills and houses.
  final int seed;

  /// One of the pictures of the game instead of all of this.
  final MissionId? like;

  Picture copyWith({
    PictureTime? time,
    PicturePlace? place,
    PictureSky? sky,
    Set<PictureExtra>? extras,
    UnitType? Function()? front,
    UnitType? Function()? back,
    int? seed,
  }) => Picture(
    time: time ?? this.time,
    place: place ?? this.place,
    sky: sky ?? this.sky,
    extras: extras ?? this.extras,
    front: front == null ? this.front : front(),
    back: back == null ? this.back : back(),
    seed: seed ?? this.seed,
  );

  Map<String, dynamic> toJson() => {
    'time': time.name,
    'place': place.name,
    'sky': sky.name,
    'extras': [for (final e in extras) e.name],
    'front': ?front?.name,
    'back': ?back?.name,
    'seed': seed,
    'like': ?like?.name,
  };

  /// What fits the map and the goal of [draft], always the same for the same
  /// draft. With [random] something else that fits as well.
  factory Picture.suggest(Draft draft, [Random? random]) {
    final dice =
        random ??
        Random(draft.id.codeUnits.fold<int>(7, (h, c) => (h * 31 + c) % 99991));
    T any<T>(List<T> of) => of[dice.nextInt(of.length)];

    final size = draft.cells.length;
    double share(bool Function(String) test) =>
        draft.cells.where(test).length / size;
    final sea = share((c) => c == Draft.sea);
    // Of the land only, so that small islands count as well.
    double ofLand(String letters) =>
        share(letters.contains) / max(0.01, 1 - sea);

    // Who matters most: marked units, then the largest ones of each side.
    UnitType? leader(int owner) {
      final all = [
        for (final u in draft.units)
          if (u.owner == owner) u,
      ];
      if (all.isEmpty) return null;
      int worth(Setup u) =>
          (u.tag == null ? 0 : 100) + draft.rules[u.type].buildTime;
      return all.reduce((a, b) => worth(b) > worth(a) ? b : a).type;
    }

    final front =
        leader(0) ?? (sea > 0.45 ? UnitType.transport : UnitType.army);
    final back = leader(1);
    final isNaval = [
      front,
      ?back,
    ].any((t) => draft.rules.has(t) && draft.rules[t].domain == Domain.sea);
    final place = random != null && dice.nextInt(4) == 0 && !isNaval
        ? any(PicturePlace.values)
        : isNaval && sea > 0.5
        ? any([PicturePlace.sea, PicturePlace.coast])
        : ofLand('d') > 0.2
        ? PicturePlace.desert
        : ofLand('mp') > 0.15
        ? PicturePlace.mountains
        : ofLand('f') > 0.2
        ? PicturePlace.forest
        : sea > 0.55
        ? PicturePlace.coast
        : any([PicturePlace.plains, PicturePlace.town]);
    final holds = draft.goal is Defend;
    return Picture(
      time: any(PictureTime.values),
      place: place,
      sky: draft.goal is Conquer && (draft.goal as Conquer).secret
          ? PictureSky.fog
          : place == PicturePlace.desert
          ? PictureSky.clear
          : any(const [
              PictureSky.clear,
              PictureSky.clear,
              PictureSky.clouds,
              PictureSky.clouds,
              PictureSky.fog,
              PictureSky.rain,
            ]),
      extras: {
        if (holds) ...{PictureExtra.fort, PictureExtra.lights},
        if (draft.goal is Sink || draft.goal is Raze) ...{
          PictureExtra.smoke,
          PictureExtra.blast,
        },
        if (draft.resources.isNotEmpty) PictureExtra.derrick,
        if (dice.nextInt(3) == 0)
          any(const [
            PictureExtra.birds,
            PictureExtra.planes,
            PictureExtra.smoke,
          ]),
      },
      front: front,
      back: back,
      seed: dice.nextInt(1000),
    );
  }
}
