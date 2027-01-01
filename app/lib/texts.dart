import 'package:empire_core/empire_core.dart';
import 'package:empire_protocol/empire_protocol.dart';

import 'game_controller.dart';
import 'city_names.dart';
import 'l10n/app_localizations.dart';
import 'session/campaign.dart';
import 'session/career.dart';
import 'session/guide.dart';
import 'session/picture.dart';
import 'session/workshop.dart';

extension GameTexts on AppLocalizations {
  String unitName(UnitType type) => switch (type) {
    UnitType.army => army,
    UnitType.fighter => fighter,
    UnitType.destroyer => destroyer,
    UnitType.submarine => submarine,
    UnitType.transport => transport,
    UnitType.cruiser => cruiser,
    UnitType.carrier => carrier,
    UnitType.battleship => battleship,
    UnitType.tank => tank,
    UnitType.bomber => bomber,
    UnitType.airbase => airbase,
    UnitType.lightArtillery => lightArtillery,
    UnitType.heavyArtillery => heavyArtillery,
    UnitType.antiAir => antiAir,
    UnitType.truck => truck,
    UnitType.helicopter => helicopter,
    UnitType.airTransport => airTransport,
    UnitType.patrolBoat => patrolBoat,
    UnitType.surfacedSub => surfacedSub,
    UnitType.deepSub => deepSub,
    UnitType.engineer => engineer,
    UnitType.seaBee => seaBee,
    UnitType.port => port,
    UnitType.fort => fort,
    UnitType.scoutSatellite => scoutSatellite,
    UnitType.armedSatellite => armedSatellite,
    UnitType.shortMissile => shortMissile,
    UnitType.longMissile => longMissile,
    UnitType.shortNuke => shortNuke,
    UnitType.longNuke => longNuke,
    UnitType.oilfield => oilfield,
    UnitType.supply => supply,
  };

  /// What is special about a unit.
  String guideText(UnitType type, RuleSet rules) => [
    _guideText(type, rules),
    if (rules.canDigIn(type)) guideDigsIn,
    if (rules[type].fireRange > 0 && rules[type].domain == Domain.sea)
      guideShipFires,
    if (type == UnitType.airbase && rules.carriesTroops(type)) guideBaseTroops,
    if (type == UnitType.carrier && rules.has(UnitType.helicopter))
      guideCarrierHelicopters,
  ].join(' ');

  String _guideText(UnitType type, RuleSet rules) => switch (type) {
    UnitType.army => rules.has(UnitType.tank) ? guideArmyAdvanced : guideArmy,
    UnitType.fighter =>
      rules.has(UnitType.bomber) ? guideFighterAdvanced : guideFighter,
    UnitType.tank => guideTank,
    UnitType.bomber => guideBomber,
    UnitType.airbase => guideAirbase,
    UnitType.lightArtillery => guideLightArtillery,
    UnitType.heavyArtillery => guideHeavyArtillery,
    UnitType.antiAir => guideAntiAir,
    UnitType.truck => guideTruck,
    UnitType.helicopter => guideHelicopter,
    UnitType.airTransport => guideAirTransport,
    UnitType.patrolBoat => guidePatrolBoat,
    UnitType.surfacedSub => guideSurfacedSub,
    UnitType.deepSub => guideDeepSub,
    UnitType.engineer => guideEngineer,
    UnitType.seaBee => guideSeaBee,
    UnitType.port => guidePort,
    UnitType.fort => guideFort,
    UnitType.scoutSatellite => guideScoutSatellite,
    UnitType.armedSatellite => guideArmedSatellite,
    UnitType.shortMissile => guideShortMissile,
    UnitType.longMissile => guideLongMissile,
    UnitType.shortNuke => guideShortNuke,
    UnitType.longNuke => guideLongNuke,
    UnitType.oilfield => guideOilfield,
    UnitType.supply => guideSupply,
    UnitType.destroyer => guideDestroyer,
    UnitType.submarine => guideSubmarine,
    UnitType.transport => guideTransport,
    UnitType.cruiser => guideCruiser,
    UnitType.carrier => guideCarrier,
    UnitType.battleship => guideBattleship,
  };

  /// A chance in percent. Nothing is ever quite certain.
  String percent(double chance) => percentOf(percentage(chance));

  /// What [u] does by itself, null without an order.
  String? orderOf(Unit u, RoutePlanner routes) => switch (u.order) {
    null => u.guards == null ? null : escortResumes,
    Explore(via: _?) => orderMoves,
    Explore()
        when u.fuel != null &&
            u.fuel! < routes.rules[u.type].fuel! &&
            routes.isHome(u) =>
      orderRefuels,
    final order => orderName(order),
  };

  String orderName(Order order) => switch (order) {
    Sentry() => orderSentry,
    DigIn() => orderDugIn,
    Construct(work: Work.clearMine) => orderClears,
    Construct(work: Work.mine) => orderLays,
    Construct(:final work) => orderWork(workName(work)),
    RoadTo() => orderRoadTo,
    Explore() => orderExplore,
    GoTo() => orderGoTo,
    Gather() => orderGather,
    Escort() => orderEscort,
    GoHome() => orderHome,
    Loading() => orderLoading,
    Patrol() => orderPatrol,
  };

  /// Who gathers in a rally area.
  String areaFor(Domain? only) => switch (only) {
    Domain.land => areaForLand,
    Domain.sea => areaForSea,
    _ => areaForBoth,
  };

  /// How many units find room in a rally area.
  String areaRoom(RoutePlanner routes, RallyArea area) {
    final (:troops, :ships) = routes.roomIn(area);
    return troops + ships == 0
        ? areaNoRoom
        : [
            if (troops > 0) areaRoomLand(troops),
            if (ships > 0) areaRoomSea(ships),
          ].join(' · ');
  }

  /// Such as "4 × Army, 1 × Tank".
  String unitCounts(Iterable<Unit> units) {
    final counts = <UnitType, int>{};
    for (final u in units) {
      counts[u.type] = (counts[u.type] ?? 0) + 1;
    }
    return [for (final e in counts.entries) '${e.value} × ${unitName(e.key)}']
        .join(', ');
  }

  String workName(Work work) => switch (work) {
    Work.road => workRoad,
    Work.mine => workMine,
    Work.clearMine => workClearMine,
    Work.airbase => airbase,
    Work.port => port,
    Work.fort => fort,
    Work.oilfield => oilfield,
  };

  String readinessName(int readiness) => switch (readiness) {
    0 => readiness0,
    1 => readiness1,
    2 => readiness2,
    3 => readiness3,
    4 => readiness4,
    _ => readiness5,
  };

  String experienceName(int xp) => switch (RuleSet.maxReadiness(xp)) {
    RuleSet.startReadiness => experienceGreen,
    4 => experienceProven,
    _ => experienceHardened,
  };

  /// When a unit reaches its destination, or null if it has no final one.
  String? arrival(PlannedRoute plan) => plan.path == null
      ? noRoute
      : switch (plan.turns) {
          null => null,
          0 => arrivesNow,
          final n => routeTurns(n),
        };

  /// How long [city] still needs for [type].
  String buildStatus(City city, UnitType type, PlayerView view) =>
      turnsLeft(view.turnsLeft(city, type));

  /// What is special about [city]: how well it builds, and what best.
  List<String> cityQuality(City city) => [
    cityEfficiency(city.efficiency),
    if (city.specialty case final type?) citySpecialty(unitName(type)),
  ];

  /// How many units the player has and can support. Tells how much longer
  /// building takes if there are too many.
  String unitLimit(PlayerView view) => [
    unitsOfLimit(view.units.length, view.units.length + view.unitsToSpare),
    if (view.drain > 100) buildsSlower(view.drain - 100),
  ].join(' · ');

  /// What the city at [pos] has in store, and what is on its way there.
  String supplyStatus(City city, PlayerView view) {
    final coming = [
      for (final d in view.deliveries)
        if (d.to == city.pos) d,
    ]..sort((a, b) => a.turn - b.turn);
    return [
      supplyStored(city.supply),
      if (coming.isNotEmpty)
        supplyComing(
          coming.fold(0, (sum, d) => sum + d.amount),
          coming.first.turn - view.turn,
        ),
      if (city.scrap > 0) scrapStored(city.scrap, RuleSet.scrapPerSupply),
    ].join(' · ');
  }

  /// What an oil field does at the moment.
  String oilfieldStatus(Unit field, RuleSet rules) => field.relieves
      ? oilfieldRelieves(
          rules.freeUnits(building: 0, resting: 1) -
              rules.freeUnits(building: 0, resting: 0),
        )
      : oilfieldPumps(rules[UnitType.supply].buildTime - field.pumped);

  /// How the siege of the capital at [pos] stands. Null without that rule.
  String? siegeInfo(PlayerView view, int pos) {
    if (!view.rules.hasSieges || view.capitals[pos] == null) return null;
    final ring = view.ringAround(pos);
    if (!ring.isPossible) return siegeIsland;
    return switch (view.siegeLeft(pos)) {
      0 => siegeStarving,
      final turns? => siegeClosed(turns),
      null when ring.isClosedOnLand => siegeHarbor,
      null when ring.besiegers.isEmpty => siegeWalls,
      null when ring.open.isNotEmpty => siegeOpen(ring.open.length),
      null => siegeMissing(ring.missing),
    };
  }

  /// What is known about the foreign city at [pos].
  String cityInfo(PlayerView view, int pos, List<String> names) {
    final owner = view.knownCities[pos];
    final name = cityName(pos);
    if (owner == null) return '$name: $neutralCity';
    return [
      '$name: ${cityOf(names[owner])}',
      if (view.capitals[pos] == owner)
        owner == view.player ? capitalYours : capitalTheirs,
      ?siegeInfo(view, pos),
      if (view.scouted[pos] case final report?)
        scouted(switch (report.production) {
          null => nothing,
          final type => unitName(type),
        }, report.turn),
    ].join('\n');
  }

  /// Where [pos] is, if a known city is near.
  String? place(PlayerView view, int pos) => switch (cityNear(view, pos)) {
    null => null,
    final city when city == pos => placeIn(cityName(city)),
    final city => placeNear(cityName(city)),
  };

  String violation(Violation reason) => switch (reason) {
    Violation.noMovesLeft => errNoMoves,
    Violation.impassable => errImpassable,
    Violation.occupied => errOccupied,
    Violation.outOfRange => errOutOfRange,
    Violation.wrongGround => violWrongGround,
    Violation.notInTheOpen => violNotInTheOpen,
    Violation.dugIn => violDugIn,
    Violation.cannotAttack => errCannotAttack,
    Violation.notLaunched => violNotLaunched,
    _ => errOther,
  };

  String notice(Notice notice, List<String> names) {
    final name = names[notice.seat];
    return switch (notice.kind) {
      NoticeKind.newTicket => noticeNewTicket(name),
      NoticeKind.missedTurn => noticeMissed(name),
      NoticeKind.away => noticeAway(name),
      NoticeKind.returned => noticeReturned(name),
      NoticeKind.said => saidBy(name, phrase(notice.phrase!)),
    };
  }

  String lesson(Lesson lesson) => switch (lesson) {
    Lesson.production => lessonProduction,
    Lesson.endTurn => lessonEndTurn,
    Lesson.endMoves => lessonEndMoves,
    Lesson.failed => lessonFailed,
    Lesson.capital => lessonCapital,
    Lesson.garrison => lessonGarrison,
    Lesson.encircle => lessonEncircle,
    Lesson.storm => lessonStorm,
    Lesson.besieged => lessonBesieged,
    Lesson.harbor => lessonHarbor,
    Lesson.lookout => lessonLookout,
    Lesson.cover => lessonCover,
    Lesson.land => lessonLand,
    Lesson.fighter => lessonFighter,
    Lesson.scout => lessonScout,
    Lesson.submarine => lessonSubmarine,
    Lesson.destroyer => lessonDestroyer,
    Lesson.carrier => lessonCarrier,
    Lesson.enemy => lessonEnemy,
    Lesson.damaged => lessonDamaged,
    Lesson.captured => lessonCaptured,
    Lesson.capture => lessonCapture,
    Lesson.sail => lessonSail,
    Lesson.move => lessonMove,
    Lesson.fog => lessonFog,
    Lesson.journey => lessonJourney,
    Lesson.explore => lessonExplore,
    Lesson.next => lessonNext,
    Lesson.repeat => lessonRepeat,
    Lesson.fastForward => lessonFastForward,
    Lesson.units => lessonUnits,
    Lesson.tank => lessonTank,
    Lesson.bomber => lessonBomber,
    Lesson.airbase => lessonAirbase,
    Lesson.quality => lessonQuality,
    Lesson.specialty => lessonSpecialty,
    Lesson.ground => lessonGround,
    Lesson.fire => lessonFire,
    Lesson.truck => lessonTruck,
    Lesson.dig => lessonDig,
    Lesson.tired => lessonTired,
    Lesson.drop => lessonDrop,
    Lesson.dive => lessonDive,
    Lesson.construct => lessonConstruct,
    Lesson.oil => lessonOil,
    Lesson.supply => lessonSupply,
    Lesson.launch => lessonLaunch,
    Lesson.comeDown => lessonComeDown,
    Lesson.strike => lessonStrike,
  };

  String rivalName(Rival rival) => switch (rival) {
    Rival.easy => computerEasy,
    Rival.normal => computerNormal,
    Rival.hard => computerHard,
    Rival.veryHard => computerVeryHard,
    Rival.human => rivalHuman,
  };

  /// Everything that is told about a mission. The bonuses are in the order of
  /// [Mission.bonuses].
  ({
    String name,
    String goal,
    String before,
    String after,
    List<String> bonuses,
  })
  missionText(MissionRef id) => switch (id) {
    OwnMission(:final draft) => (
      name: draft.name.isEmpty ? unnamed : draft.name,
      goal: goalText(draft),
      before: draft.before,
      after: draft.after,
      bonuses: [for (final b in draft.bonuses) bonusText(b, draft)],
    ),
    MissionId.steps => (
      name: stepsName,
      goal: stepsGoal,
      before: stepsBefore,
      after: stepsAfter,
      bonuses: const [],
    ),
    MissionId.town => (
      name: townName,
      goal: townGoal,
      before: townBefore,
      after: townAfter,
      bonuses: const [],
    ),
    MissionId.overseas => (
      name: overseasName,
      goal: overseasGoal,
      before: overseasBefore,
      after: overseasAfter,
      bonuses: const [],
    ),
    MissionId.contact => (
      name: contactName,
      goal: contactGoal,
      before: contactBefore,
      after: contactAfter,
      bonuses: const [],
    ),
    MissionId.fog => (
      name: fogName,
      goal: fogGoal,
      before: fogBefore,
      after: fogAfter,
      bonuses: const [],
    ),
    MissionId.depths => (
      name: depthsName,
      goal: depthsGoal,
      before: depthsBefore,
      after: depthsAfter,
      bonuses: const [],
    ),
    MissionId.capitals => (
      name: capitalsName,
      goal: capitalsGoal,
      before: capitalsBefore,
      after: capitalsAfter,
      bonuses: const [],
    ),
    MissionId.lookout => (
      name: lookoutName,
      goal: lookoutGoal,
      before: lookoutBefore,
      after: lookoutAfter,
      bonuses: const [],
    ),
    MissionId.undergrowth => (
      name: undergrowthName,
      goal: undergrowthGoal,
      before: undergrowthBefore,
      after: undergrowthAfter,
      bonuses: const [],
    ),
    MissionId.encircle => (
      name: encircleName,
      goal: encircleGoal,
      before: encircleBefore,
      after: encircleAfter,
      bonuses: const [],
    ),
    MissionId.besieged => (
      name: besiegedName,
      goal: besiegedGoal,
      before: besiegedBefore,
      after: besiegedAfter,
      bonuses: const [],
    ),
    MissionId.carrier => (
      name: carrierName,
      goal: carrierGoal,
      before: carrierBefore,
      after: carrierAfter,
      bonuses: const [],
    ),
    MissionId.sandvik => (
      name: sandvikName,
      goal: sandvikGoal,
      before: sandvikBefore,
      after: sandvikAfter,
      bonuses: [bonusWithin(_within(id)), sandvikKeep],
    ),
    MissionId.brennholm => (
      name: brennholmName,
      goal: brennholmGoal,
      before: brennholmBefore,
      after: brennholmAfter,
      bonuses: [brennholmOwns, brennholmHunt],
    ),
    MissionId.convoy => (
      name: convoyName,
      goal: convoyGoal,
      before: convoyBefore,
      after: convoyAfter,
      bonuses: [convoyKeep, convoyHunt],
    ),
    MissionId.crow => (
      name: crowName,
      goal: crowGoal,
      before: crowBefore,
      after: crowAfter,
      bonuses: [crowKeep, bonusWithin(_within(id))],
    ),
    MissionId.shipyards => (
      name: shipyardsName,
      goal: shipyardsGoal,
      before: shipyardsBefore,
      after: shipyardsAfter,
      bonuses: [bonusWithin(_within(id)), shipyardsOwns],
    ),
    MissionId.varnstadt => (
      name: varnstadtName,
      goal: varnstadtGoal,
      before: varnstadtBefore,
      after: varnstadtAfter,
      bonuses: [bonusWithin(_within(id)), varnstadtOwns],
    ),
    MissionId.passes => (
      name: passesName,
      goal: passesGoal,
      before: passesBefore,
      after: passesAfter,
      bonuses: const [],
    ),
    MissionId.workshops => (
      name: workshopsName,
      goal: workshopsGoal,
      before: workshopsBefore,
      after: workshopsAfter,
      bonuses: const [],
    ),
    MissionId.bombing => (
      name: bombingName,
      goal: bombingGoal,
      before: bombingBefore,
      after: bombingAfter,
      bonuses: const [],
    ),
    MissionId.outpost => (
      name: outpostName,
      goal: outpostGoal,
      before: outpostBefore,
      after: outpostAfter,
      bonuses: const [],
    ),
    MissionId.pincer => (
      name: pincerName,
      goal: pincerGoal,
      before: pincerBefore,
      after: pincerAfter,
      bonuses: const [],
    ),
    MissionId.barrage => (
      name: barrageName,
      goal: barrageGoal,
      before: barrageBefore,
      after: barrageAfter,
      bonuses: const [],
    ),
    MissionId.trenches => (
      name: trenchesName,
      goal: trenchesGoal,
      before: trenchesBefore,
      after: trenchesAfter,
      bonuses: const [],
    ),
    MissionId.haulage => (
      name: haulageName,
      goal: haulageGoal,
      before: haulageBefore,
      after: haulageAfter,
      bonuses: const [],
    ),
    MissionId.paradrop => (
      name: paradropName,
      goal: paradropGoal,
      before: paradropBefore,
      after: paradropAfter,
      bonuses: const [],
    ),
    MissionId.stalking => (
      name: stalkingName,
      goal: stalkingGoal,
      before: stalkingBefore,
      after: stalkingAfter,
      bonuses: const [],
    ),
    MissionId.roadworks => (
      name: roadworksName,
      goal: roadworksGoal,
      before: roadworksBefore,
      after: roadworksAfter,
      bonuses: const [],
    ),
    MissionId.orbiting => (
      name: orbitingName,
      goal: orbitingGoal,
      before: orbitingBefore,
      after: orbitingAfter,
      bonuses: const [],
    ),
    MissionId.fallout => (
      name: falloutName,
      goal: falloutGoal,
      before: falloutBefore,
      after: falloutAfter,
      bonuses: const [],
    ),
    MissionId.blackGold => (
      name: blackGoldName,
      goal: blackGoldGoal,
      before: blackGoldBefore,
      after: blackGoldAfter,
      bonuses: const [],
    ),
    MissionId.firstSnow => (
      name: firstSnowName,
      goal: firstSnowGoal,
      before: firstSnowBefore,
      after: firstSnowAfter,
      bonuses: [bonusWithin(_within(id)), firstSnowKeep],
    ),
    MissionId.eschenPass => (
      name: eschenPassName,
      goal: eschenPassGoal,
      before: eschenPassBefore,
      after: eschenPassAfter,
      bonuses: [eschenPassOwns, eschenPassHunt],
    ),
    MissionId.nightRaid => (
      name: nightRaidName,
      goal: nightRaidGoal,
      before: nightRaidBefore,
      after: nightRaidAfter,
      bonuses: [bonusWithin(_within(id)), nightRaidKeep],
    ),
    MissionId.ironworks => (
      name: ironworksName,
      goal: ironworksGoal,
      before: ironworksBefore,
      after: ironworksAfter,
      bonuses: [bonusWithin(_within(id)), ironworksOwns],
    ),
    MissionId.lastKeep => (
      name: lastKeepName,
      goal: lastKeepGoal,
      before: lastKeepBefore,
      after: lastKeepAfter,
      bonuses: [bonusWithin(_within(id)), lastKeepOwns],
    ),
    MissionId.signal => (
      name: signalName,
      goal: signalGoal,
      before: signalBefore,
      after: signalAfter,
      bonuses: [bonusWithin(_within(id)), signalKeep],
    ),
    MissionId.deepWaters => (
      name: deepWatersName,
      goal: deepWatersGoal,
      before: deepWatersBefore,
      after: deepWatersAfter,
      bonuses: [deepWatersKeep, deepWatersHunt],
    ),
    MissionId.northRoad => (
      name: northRoadName,
      goal: northRoadGoal,
      before: northRoadBefore,
      after: northRoadAfter,
      bonuses: [bonusWithin(_within(id)), northRoadKeep],
    ),
    MissionId.oilRush => (
      name: oilRushName,
      goal: oilRushGoal,
      before: oilRushBefore,
      after: oilRushAfter,
      bonuses: [bonusWithin(_within(id)), oilRushOwns],
    ),
    MissionId.redSky => (
      name: redSkyName,
      goal: redSkyGoal,
      before: redSkyBefore,
      after: redSkyAfter,
      bonuses: [bonusWithin(_within(id)), redSkyHunt],
    ),
    MissionId.petrel => (
      name: petrelName,
      goal: petrelGoal,
      before: petrelBefore,
      after: petrelAfter,
      bonuses: [petrelOwns, bonusWithin(_within(id))],
    ),
    MissionId.archipelago => (
      name: archipelagoName,
      goal: archipelagoGoal,
      before: archipelagoBefore,
      after: archipelagoAfter,
      bonuses: [bonusWithin(_within(id)), archipelagoHunt],
    ),
    MissionId.carrierDuel => (
      name: carrierDuelName,
      goal: carrierDuelGoal,
      before: carrierDuelBefore,
      after: carrierDuelAfter,
      bonuses: [carrierDuelKeep, bonusWithin(_within(id))],
    ),
    MissionId.blockade => (
      name: blockadeName,
      goal: blockadeGoal,
      before: blockadeBefore,
      after: blockadeAfter,
      bonuses: [blockadeOwns, blockadeHunt],
    ),
    MissionId.cauldron => (
      name: cauldronName,
      goal: cauldronGoal,
      before: cauldronBefore,
      after: cauldronAfter,
      bonuses: [bonusWithin(_within(id)), cauldronKeep],
    ),
    MissionId.divided => (
      name: dividedName,
      goal: dividedGoal,
      before: dividedBefore,
      after: dividedAfter,
      bonuses: [bonusWithin(_within(id)), dividedOwns],
    ),
    MissionId.theWall => (
      name: theWallName,
      goal: theWallGoal,
      before: theWallBefore,
      after: theWallAfter,
      bonuses: [bonusWithin(_within(id)), theWallKeep],
    ),
    MissionId.gusher => (
      name: gusherName,
      goal: gusherGoal,
      before: gusherBefore,
      after: gusherAfter,
      bonuses: [bonusWithin(_within(id)), gusherOwns],
    ),
    _ => throw ArgumentError.value(id),
  };

  /// With its number, or as a scenario of its own.
  String missionTitle(MissionRef id) => switch (numberOf(id)) {
    null => scenarioN(missionText(id).name),
    final n => missionN(n, missionText(id).name),
  };

  int _within(MissionRef id) =>
      id.mission.bonuses.whereType<Within>().single.turns;

  ({String name, String intro, String hint, String short, String done})
  partText(CampaignPart part) => switch (part) {
    CampaignPart.training => (
      name: trainingTitle,
      intro: trainingIntro,
      hint: trainingHint,
      short: trainingShort,
      done: trainingDone,
    ),
    CampaignPart.fogWar => (
      name: campaignTitle,
      intro: campaignIntro,
      hint: campaignHint,
      short: fogWarShort,
      done: campaignDone,
    ),
    CampaignPart.advanced => (
      name: advancedTitle,
      intro: advancedIntro,
      hint: courseHint,
      short: advancedShort,
      done: advancedDone,
    ),
    CampaignPart.expert => (
      name: expertTitle,
      intro: expertIntro,
      hint: courseHint,
      short: expertShort,
      done: expertDone,
    ),
    CampaignPart.highlands => (
      name: highlandsTitle,
      intro: highlandsIntro,
      hint: campaignHint,
      short: highlandsShort,
      done: highlandsDone,
    ),
    CampaignPart.stormPetrel => (
      name: stormPetrelTitle,
      intro: stormPetrelIntro,
      hint: campaignHint,
      short: stormPetrelShort,
      done: stormPetrelDone,
    ),
    CampaignPart.scenarios => (
      name: scenarios,
      intro: scenariosHint,
      hint: scenariosHint,
      short: scenariosHint,
      done: scenariosHint,
    ),
  };

  String missionLevelName(MissionLevel level) => switch (level) {
    MissionLevel.easy => missionEasy,
    MissionLevel.normal => missionNormal,
    MissionLevel.hard => missionHard,
  };

  String awardName(Award award) => switch (award) {
    Award.firstCity => awardFirstCity,
    Award.firstWin => awardFirstWin,
    Award.hardWin => awardHardWin,
    Award.veryHardWin => awardVeryHardWin,
    Award.humanWin => awardHumanWin,
    Award.threeRivals => awardThreeRivals,
    Award.largeMap => awardLargeMap,
    Award.quickWin => awardQuickWin,
    Award.noCityLost => awardNoCityLost,
    Award.tenWins => awardTenWins,
    Award.allRules => awardAllRules,
    Award.hundredCities => awardHundredCities,
    Award.firstMission => awardFirstMission,
    Award.training => awardTraining,
    Award.allCourses => awardAllCourses,
    Award.fogWar => awardFogWar,
    Award.highlands => awardHighlands,
    Award.stormPetrel => awardStormPetrel,
    Award.allScenarios => awardAllScenarios,
    Award.hardMission => awardHardMission,
    Award.allStars => awardAllStars,
    Award.hardCampaign => awardHardCampaign,
  };

  String awardHint(Award award) => switch (award) {
    Award.firstCity => awardFirstCityHint,
    Award.firstWin => awardFirstWinHint,
    Award.hardWin => awardHardWinHint,
    Award.veryHardWin => awardVeryHardWinHint,
    Award.humanWin => awardHumanWinHint,
    Award.threeRivals => awardThreeRivalsHint,
    Award.largeMap => awardLargeMapHint,
    Award.quickWin => awardQuickWinHint(Award.quickTurns),
    Award.noCityLost => awardNoCityLostHint,
    Award.tenWins => awardTenWinsHint,
    Award.allRules => awardAllRulesHint,
    Award.hundredCities => awardHundredCitiesHint,
    Award.firstMission => awardFirstMissionHint,
    Award.training => awardTrainingHint,
    Award.allCourses => awardAllCoursesHint,
    Award.fogWar => awardFogWarHint,
    Award.highlands => awardHighlandsHint,
    Award.stormPetrel => awardStormPetrelHint,
    Award.allScenarios => awardAllScenariosHint,
    Award.hardMission => awardHardMissionHint,
    Award.allStars => awardAllStarsHint,
    Award.hardCampaign => awardHardCampaignHint,
  };

  String rulesName(RuleSet rules) => switch (rules.plain) {
    RuleSet.basic => rulesBasic,
    RuleSet.advanced => rulesAdvanced,
    _ when rules.isExpert => rulesExpert,
    _ => rulesOriginal,
  };

  /// The name together with the options, if any.
  String rulesTitle(RuleSet rules) => rules.options.isEmpty
      ? rulesName(rules)
      : rulesWith(rulesName(rules), rules.options.map(optionName).join(', '));

  /// Only the options, if there are any.
  String rulesShort(RuleSet rules) => rules.options.isEmpty
      ? rulesName(rules)
      : optionLabel(rules.options.map(optionName).join(', '));

  String optionName(RuleOption option) => switch (option) {
    RuleOption.airborne => optionAirborne,
    RuleOption.deepSea => optionDeepSea,
    RuleOption.building => optionBuilding,
    RuleOption.missiles => optionMissiles,
    RuleOption.nukes => optionNukes,
    RuleOption.economy => optionEconomy,
    RuleOption.capital => optionCapital,
    RuleOption.highGround => optionHighGround,
    RuleOption.woodland => optionWoodland,
    RuleOption.siege => optionSiege,
  };

  String optionHint(RuleOption option) => switch (option) {
    RuleOption.airborne => optionAirborneHint,
    RuleOption.deepSea => optionDeepSeaHint,
    RuleOption.building => optionBuildingHint,
    RuleOption.missiles => optionMissilesHint,
    RuleOption.nukes => optionNukesHint,
    RuleOption.economy => optionEconomyHint,
    RuleOption.capital => optionCapitalHint,
    RuleOption.highGround => optionHighGroundHint,
    RuleOption.woodland => optionWoodlandHint,
    RuleOption.siege => optionSiegeHint,
  };

  String rulesHint(RuleSet rules) => switch (rules.plain) {
    RuleSet.basic => rulesBasicHint,
    RuleSet.advanced => rulesAdvancedHint,
    _ when rules.isExpert => rulesExpertHint,
    _ => rulesOriginalHint,
  };
  String groundName(Ground ground) => switch (ground) {
    Ground.clear => groundClear,
    Ground.forest => groundForest,
    Ground.hills => groundHills,
    Ground.river => groundRiver,
    Ground.swamp => groundSwamp,
    Ground.desert => groundDesert,
    Ground.mountain => groundMountain,
    Ground.peak => groundPeak,
    Ground.deep => groundDeep,
    Ground.waste => groundWaste,
  };

  /// What [ground] does to armies, according to the rules.
  String groundEffect(Ground ground, RuleSet rules) {
    if (ground == Ground.deep) return groundDeepHint;
    if (ground == Ground.waste) return groundWasteHint;
    final effects = [
      if (rules.moveCost(UnitType.army, ground) == null)
        rules.has(UnitType.engineer) &&
                rules.moveCost(UnitType.engineer, ground) != null
            ? groundEngineers
            : groundBlocked
      else if (rules.has(UnitType.tank))
        if (rules.moveCost(UnitType.tank, ground) case final cost?)
          ?(cost > 1 ? groundSlow : null)
        else
          groundNoTanks,
      if (rules.has(UnitType.tank) &&
          rules.hasCover(UnitType.tank, UnitType.army, ground))
        groundCoverTanks,
      if (rules.has(UnitType.airbase) && rules.canSettleOn(ground)) groundBase,
      if (rules.hasCover(UnitType.fighter, UnitType.army, ground)) groundCover,
      if (rules.has(UnitType.patrolBoat) &&
          rules.enterCost(UnitType.patrolBoat, Terrain.land, ground) != null)
        groundBoats,
      if (rules.has(UnitType.helicopter) &&
          rules.enterCost(UnitType.helicopter, Terrain.land, ground) == null)
        groundNoHelicopters,
      if (rules.seesFromHills && rules.canStandHigh(UnitType.army, ground))
        groundWideView,
      if (rules.hidesInWoods && ground == Ground.forest) groundHides,
    ];
    return effects.isEmpty ? groundPlain : effects.join(' ');
  }

  String sightName(Sight sight) => switch (sight) {
    Sight.fog => sightFog,
    Sight.map => sightMap,
    Sight.all => sightAll,
  };

  String phrase(Phrase phrase) => switch (phrase) {
    Phrase.hello => phraseHello,
    Phrase.goodMove => phraseGoodMove,
    Phrase.ouch => phraseOuch,
    Phrase.thanks => phraseThanks,
    Phrase.sorry => phraseSorry,
    Phrase.comeOn => phraseComeOn,
    Phrase.soon => phraseSoon,
    Phrase.tomorrow => phraseTomorrow,
    Phrase.goodGame => phraseGoodGame,
  };

  String serverError(ServerError error) => switch (error) {
    ServerError.version => srvVersion,
    ServerError.wrongPassword => srvPassword,
    ServerError.unknownCode => srvUnknownCode,
    ServerError.unknownTicket => srvUnknownTicket,
    ServerError.tooLate => srvTooLate,
    ServerError.serverFull => srvFull,
    ServerError.tooManyAttempts => srvTooMany,
    ServerError.mapFailed => mapFailed,
    ServerError.replaced => srvReplaced,
    ServerError.unknownWork => srvUnknownWork,
    ServerError.blocked => srvBlocked,
    ServerError.badRequest ||
    ServerError.notAllowed ||
    ServerError.internal => srvOther,
  };

  /// How long a turn may take.
  String limit(int? seconds) => switch (seconds) {
    null => limitNone,
    final s when s >= 2 * 86400 => limitDays(s ~/ 86400),
    final s when s >= 3600 => limitHours(s ~/ 3600),
    final s => limitMinutes(s ~/ 60),
  };

  /// Time left, as short as possible.
  String timeLeft(Duration left) => left.inHours >= 48
      ? leftDays(left.inDays)
      : left.inMinutes >= 60
      ? leftHours(left.inHours)
      : leftMinutes(left.inMinutes + 1);

  /// [text] with the state of the survivor, unless a single hit destroys it.
  String _withDamage(String text, Combat event, RuleSet rules) {
    final type = event.attackerWon ? event.attacker : event.defender;
    final hp = event.survivorHp, full = rules[type].hp;
    if (full == 1) return text;
    final unit = unitName(type);
    final state = hp == full
        ? evUnharmed(unit)
        : event.survivorDamage == 0
        ? evNotHit(unit, hp, full)
        : evDamaged(unit, hp, full);
    return '$text\n$state';
  }

  /// A line for the report, or null if the event is not worth one.
  String? describe(
    GameEvent event,
    int viewer,
    List<String> names,
    RuleSet rules,
  ) {
    switch (event) {
      case UnitMoved() || TurnStarted() || GameWon():
        return null;
      case Combat():
        final a = unitName(event.attacker), b = unitName(event.defender);
        if (event.attackerOwner == viewer) {
          final enemy = names[event.defenderOwner];
          return _withDamage(
            event.attackerWon
                ? evAttackWon(a, b, enemy)
                : evAttackLost(a, b, enemy),
            event,
            rules,
          );
        }
        if (event.defenderOwner == viewer) {
          final enemy = names[event.attackerOwner];
          return _withDamage(
            event.attackerWon
                ? evDefenseLost(b, a, enemy)
                : evDefenseWon(b, a, enemy),
            event,
            rules,
          );
        }
        return evBattleSeen(
          names[event.attackerOwner],
          names[event.defenderOwner],
        );
      case CityAttacked(:final result):
        final mine = event.attackerOwner == viewer;
        final attacker = names[event.attackerOwner];
        final city = cityName(event.city);
        if (!mine && event.previousOwner != viewer) {
          return evCitySeen(attacker, city);
        }
        final explodes = rules[event.attacker].explodes;
        final shells = rules[event.attacker].shellsCities || explodes;
        return switch (result) {
          CityAttackResult.captured =>
            mine ? evCityCaptured(city) : evCityLost(city, attacker),
          CityAttackResult.repelled =>
            mine ? evCityRepelled(city) : evCityHeld(city, attacker),
          CityAttackResult.missed => evShellMissed(city),
          CityAttackResult.unitDestroyed when shells => evShellUnit(city),
          CityAttackResult.productionReset when shells => evShellCity(
            city,
            explodes ? RuleSet.missileDamage : RuleSet.bombDamage,
          ),
          CityAttackResult.unitDestroyed => evRaidUnit(city),
          CityAttackResult.productionReset =>
            rules[event.attacker].wrecksCities && rules.citiesDiffer
                ? evRaidEfficiency(city, RuleSet.bombDamage)
                : evRaidProduction(city),
        };
      case Shelled(:final shooterOwner, :final target, :final targetOwner):
        final gun = unitName(event.shooter);
        if (shooterOwner != viewer && targetOwner != viewer) {
          return evShellSeen(names[shooterOwner]);
        }
        if (target == null) return evShellNothing(gun);
        final victim = unitName(target);
        if (shooterOwner == viewer) {
          final enemy = names[targetOwner!];
          return event.destroyed
              ? evFireWon(gun, victim, enemy)
              : event.damage > 0
              ? evFireHit(gun, victim, enemy, event.damage)
              : evFireMissed(gun, victim, enemy);
        }
        final enemy = names[shooterOwner];
        return event.destroyed
            ? evShelledLost(victim, gun, enemy)
            : event.damage > 0
            ? evShelledHit(victim, gun, enemy, event.hpLeft, rules[target].hp)
            : evShelledMissed(victim, gun, enemy);
      case NuclearStrike(
        :final owner,
        :final worked,
        :final hadCity,
        :final units,
      ):
        final name = names[owner];
        return !worked
            ? evNukeFailed(name)
            : hadCity
            ? evNukeCity(name, units)
            : units > 0
            ? evNukeUnits(name, units)
            : evNukeField(name);
      case WorkDone(:final work):
        return switch (work) {
          Work.road => evRoad,
          Work.mine => evMineLaid,
          Work.clearMine => evMineCleared,
          _ => evBuilt(workName(work)),
        };
      case MineStruck(:final owner, :final type, :final destroyed):
        final unit = unitName(type);
        return owner != viewer
            ? evMineSeen(unit, names[owner])
            : destroyed
            ? evMineLost(unit)
            : evMineSurvived(unit);
      case SupplyUsed(:final relief, :final hurried):
        return [
          if (relief > 0) evSupplyRelief(relief),
          if (hurried > 0) evSupplyHurried(hurried),
        ].join(' · ');
      case SuppliesLost(:final city, :final amount):
        return evSuppliesLost(amount, cityName(city));
      case SiegeChanged(:final city, :final stage):
        final name = cityName(city);
        return switch (stage) {
          SiegeStage.begun => evSiegeBegun(name),
          SiegeStage.starving => evSiegeStarving(name),
          SiegeStage.broken => evSiegeBroken(name),
        };
      case CityRecovered(:final city, :final efficiency):
        return evRecovered(cityName(city), efficiency);
      case UnitBuilt(:final city, :final type):
        return evBuiltIn(cityName(city), unitName(type));
      case UnitLost(:final pos, :final type, :final reason):
        final unit = unitName(type);
        return switch (reason) {
          LossReason.outOfFuel => evLostFuel(unit),
          LossReason.noLandingSpace => evLostSpace(unit),
          LossReason.lostWithShip => evLostShip(unit),
          LossReason.shipDamaged => evLostOverboard(unit),
          LossReason.lostInCity => evLostCity(unit, cityName(pos)),
          LossReason.nuked => evLostNuked(unit),
          LossReason.starved => evLostStarved(unit),
          LossReason.disbanded => null,
        };
      case OrderHalted(:final reason):
        // The unit may be gone by now, so the text stays general.
        return switch (reason) {
          HaltReason.enemySighted => evHaltEnemy(unit),
          HaltReason.noRoute => evHaltRoute(unit),
          HaltReason.nothingToExplore => evHaltExplored(unit),
          HaltReason.lowFuel => evHaltFuel(unit),
          HaltReason.repaired => evRepaired(unit),
          HaltReason.loaded => evLoaded(unit),
          HaltReason.cityDiscovered => evHaltCity(unit),
          HaltReason.escortedLost => evHaltEscort(unit),
          HaltReason.noRoom => evHaltRoom(unit),
        };
      case AreaReady(:final area, :final count, :final ships):
        final name = String.fromCharCode(0x41 + area);
        return (ships ? evAreaShips : evAreaTroops)(name, count);
      case EnemySighted(:final type, :final owner):
        return evSighted(unitName(type), names[owner]);
      case CityDiscovered(:final city):
        return evDiscovered(cityName(city));
      case TurnsSkipped(:final count):
        return evSkipped(count);
      case SurrenderOffered(:final player):
        return evSurrender(names[player]);
      case PlayerEliminated(:final player):
        return evEliminated(names[player]);
    }
  }
}

/// [chance] in whole percent, but neither 0 nor 100.
int percentage(double chance) => (chance * 100).round().clamp(1, 99);

/// A line of the report, with the place and the own unit it is about.
typedef ReportLine = ({String text, int? pos, int? unit});

/// The own unit an event is about, if it may still be there.
int? unitOf(GameEvent event) => switch (event) {
  UnitBuilt(:final unit) ||
  WorkDone(:final unit) ||
  OrderHalted(:final unit) => unit,
  _ => null,
};

/// Where an event took place, if anywhere.
int? positionOf(GameEvent event) => switch (event) {
  UnitMoved(:final from, :final to) => to ?? from,
  Combat(:final pos) => pos,
  Shelled(:final pos) => pos,
  WorkDone(:final pos) => pos,
  MineStruck(:final pos) => pos,
  NuclearStrike(:final pos) => pos,
  CityAttacked(:final city) => city,
  UnitBuilt(:final city) => city,
  CityRecovered(:final city) => city,
  SiegeChanged(:final city) => city,
  SuppliesLost(:final city) => city,
  UnitLost(:final pos) => pos,
  OrderHalted(:final pos) => pos,
  EnemySighted(:final pos) => pos,
  AreaReady(:final pos) => pos,
  CityDiscovered(:final city) => city,
  TurnStarted() ||
  SupplyUsed() ||
  TurnsSkipped() ||
  SurrenderOffered() ||
  PlayerEliminated() ||
  GameWon() => null,
};

/// Its place in a campaign, null for those on their own.
int? numberOf(MissionRef id) => switch (id) {
  MissionId(part: CampaignPart(kind: CampaignKind.scenario)) => null,
  MissionId(:final number) => number,
  OwnMission(:final number) => number,
  _ => null,
};

/// What there is to say about what players make themselves.
extension WorkTexts on AppLocalizations {
  /// Such as "Aldau, Berheim and Corvik".
  String _cities(Draft d, Iterable<Field> fields) {
    final names = [
      for (final f in fields)
        if (d.contains(f)) d.nameOf(f),
    ];
    return switch (names) {
      [] => '?',
      [final one] => one,
      [...final first, final last] => listAnd(first.join(', '), last),
    };
  }

  String _marked(Draft d, Tag tag) {
    final all = d.marked(tag);
    return all.isEmpty
        ? '?'
        : [
            for (final e in all.entries)
              e.value == 1
                  ? unitName(e.key)
                  : '${e.value} × ${unitName(e.key)}',
          ].join(', ');
  }

  String goalText(Draft d) => switch (d.goal) {
    Conquer(secret: true) => ownGoalFind,
    Conquer(:final cities) => ownGoalConquer(_cities(d, cities)),
    Defend(:final city) => ownGoalDefend(_cities(d, [city])),
    Ashore(:final city, :final count) => ownGoalAshore(
      count,
      _cities(d, [city]),
    ),
    Sink() => ownGoalSink(_marked(d, Tag.target)),
    Have(:final type, :final count) => ownGoalHave(count, unitName(type)),
    Raze(:final city) => ownGoalRaze(_cities(d, [city])),
    Own(:final count) => ownGoalOwn(count),
  };

  String bonusText(Bonus bonus, Draft d) => switch (bonus) {
    Within(:final turns) => bonusWithin(turns),
    Keep() => ownBonusKeep(_marked(d, Tag.keep)),
    Hunt() => ownBonusHunt(_marked(d, Tag.hunt)),
    Owns(:final first, :final second, :final third) => ownBonusOwns(
      _cities(d, [first, ?second, ?third]),
    ),
  };

  String problem(Problem p) => switch (p.kind) {
    ProblemKind.noCity => problemNoCity(playerN(p.player! + 1)),
    ProblemKind.nobody => p.player == 0 ? problemNobody : problemNoOpponent,
    ProblemKind.tooMany => problemTooMany,
    ProblemKind.goalCities => problemGoalCities,
    ProblemKind.goalCity => problemGoalCity,
    ProblemKind.goalOwnCity => problemGoalOwnCity,
    ProblemKind.goalEnemyCity => problemGoalEnemyCity,
    ProblemKind.goalNeedsTime => problemGoalNeedsTime,
    ProblemKind.goalTargets => problemGoalTargets,
    ProblemKind.goalType => problemGoalType,
    ProblemKind.goalCount => problemGoalCount,
    ProblemKind.bonusKeep => problemBonusKeep,
    ProblemKind.bonusHunt => problemBonusHunt,
    ProblemKind.bonusCities => problemBonusCities,
    ProblemKind.bonusWithin => problemBonusWithin,
  };

  String tagName(Tag tag) => switch (tag) {
    Tag.target => tagTarget,
    Tag.keep => tagKeep,
    Tag.hunt => tagHunt,
  };

  String workKind(WorkKind kind) => switch (kind) {
    WorkKind.map => workMap,
    WorkKind.scenario => workScenario,
    WorkKind.campaign => workCampaign,
  };

  /// What it is, in one line.
  String workDetails(OwnWork work) => [
    workKind(work.kind),
    if (work.kind == WorkKind.campaign) missionCount(work.drafts.length),
    if (work.kind == WorkKind.map) playersN(work.draft.players),
    work.rules.map(rulesName).join(', '),
  ].join(' · ');
}

/// The words of the editor.
extension EditorTexts on AppLocalizations {
  String goalKindName(Goal goal) => switch (goal) {
    Conquer() => goalKindConquer,
    Defend() => goalKindDefend,
    Ashore() => goalKindAshore,
    Raze() => goalKindRaze,
    Sink() => goalKindSink,
    Have() => goalKindHave,
    Own() => goalKindOwn,
  };

  String pictureTimeName(PictureTime time) => switch (time) {
    PictureTime.dawn => timeDawn,
    PictureTime.day => timeDay,
    PictureTime.dusk => timeDusk,
    PictureTime.night => timeNight,
  };

  String picturePlaceName(PicturePlace place) => switch (place) {
    PicturePlace.sea => placeSea,
    PicturePlace.coast => placeCoast,
    PicturePlace.plains => placePlains,
    PicturePlace.forest => groundForest,
    PicturePlace.mountains => placeMountains,
    PicturePlace.winter => placeWinter,
    PicturePlace.desert => groundDesert,
    PicturePlace.town => placeTown,
  };

  String pictureSkyName(PictureSky sky) => switch (sky) {
    PictureSky.clear => skyClear,
    PictureSky.clouds => skyClouds,
    PictureSky.fog => skyFog,
    PictureSky.rain => skyRain,
    PictureSky.snow => skySnow,
  };

  String pictureExtraName(PictureExtra extra) => switch (extra) {
    PictureExtra.smoke => extraSmoke,
    PictureExtra.blast => extraBlast,
    PictureExtra.lights => extraLights,
    PictureExtra.birds => extraBirds,
    PictureExtra.planes => extraPlanes,
    PictureExtra.fort => extraFort,
    PictureExtra.derrick => extraDerrick,
    PictureExtra.flag => extraFlag,
  };
}

extension WorkTitle on OwnWork {
  /// Also if it was not given a name.
  String titleIn(AppLocalizations l) => title.isEmpty ? l.unnamed : title;
}
