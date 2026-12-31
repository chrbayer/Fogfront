import 'dart:async';

import 'package:empire_core/empire_core.dart';
import 'package:empire_protocol/empire_protocol.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../coach.dart';
import '../city_names.dart';
import '../game_controller.dart';
import '../l10n/app_localizations.dart';
import '../map/camera.dart';
import '../map/glyphs.dart';
import '../map/map_view.dart';
import '../map/overview.dart';
import '../online/messages_sheet.dart';
import '../online/online_session.dart';
import '../online/players_sheet.dart';
import '../online/request.dart';
import '../session/game_session.dart';
import '../session/new_session.dart';
import '../session/save_store.dart';
import '../sound/landscape.dart';
import '../sound/music.dart';
import '../sound/sounds.dart';
import '../sound/vibration.dart';
import '../texts.dart';
import '../theme.dart';
import 'city_list.dart';
import 'city_sheet.dart';
import 'dialogs.dart';
import 'fight_replay.dart';
import 'lesson_card.dart';
import 'manual_screen.dart';
import 'opponent.dart';
import 'scenery.dart';
import 'report_sheet.dart';
import 'review_screen.dart';
import 'settings_sheet.dart';
import 'stats_screen.dart';
import 'unit_list.dart';
import 'areas_sheet.dart';
import 'unit_panel.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.session, this.store, this.saves});

  final GameSession session;

  /// Null if the game is kept elsewhere.
  final SaveStore? store;

  /// Where an online game goes that is played to its end on this device.
  final SaveStore? saves;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late final GameController _controller = GameController(widget.session)
    ..onOpenCity = _openCity
    ..onInspect = _inspect
    ..onRejected = _rejected
    ..onRallySet = _rallySet
    ..onAirRouteSet = _airRouteSet
    ..onSupplyRouteSet = _supplyRouteSet
    ..onAreaSet = _areaSet
    ..onNoRoom = _noRoom
    ..onOpenArea = _openArea
    ..onChooseShip = _chooseShip;

  /// Null unless this is a guided game.
  Coach? _coach;
  final _replay = FightReplay();
  late final MapCamera _camera = MapCamera(widget.session.view.grid)
    ..coveredTop = (() => _newsKey.currentContext?.size?.height ?? 0)
    ..coveredCorner = _coveredCorner;
  final _newsKey = GlobalKey();
  late final StreamSubscription<List<GameEvent>> _events;

  /// The latest events as short lines above the map.
  List<ReportLine> _news = const [];
  Timer? _newsTimer;
  Timer? _saveTimer;
  Timer? _clock;
  Timer? _sceneTimer;
  bool _resultClosed = false;

  /// Whether the end of the game was heard, or happened before.
  late bool _endHeard = _session.isOver;

  /// The last turn that was opened on this screen, for games in which the
  /// turn begins without the player doing anything.
  int _openedTurn = 0;

  /// The last message from another player that was shown.
  int _heard = 0;
  bool _hasMap = false;

  GameSession get _session => widget.session;

  Size _coveredCorner() {
    final size = overviewSize(_camera);
    return size.isEmpty ? size : size + const Offset(8, 8);
  }

  OnlineSession? get _online => switch (_session) {
    final OnlineSession s => s,
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    music.enterGame();
    _camera.addListener(_listenSoon);
    _controller.addListener(_listenSoon);
    _listenSoon();
    WidgetsBinding.instance.addObserver(this);
    if (_session case final LocalSession s when s.guide != null) {
      _coach = Coach(_controller, s, s.guide!);
    }
    _session.addListener(_changed);
    _heard = _online?.info.said.lastOrNull?.nr ?? 0;
    _events = _session.events.listen(_showNews);
    unawaited(_save());
    if (_online?.info.limitSeconds != null) {
      _clock = Timer.periodic(
        const Duration(seconds: 10),
        (_) => setState(() {}),
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  Future<void> _open() async {
    if (_online != null) return _openOnline();
    await _session.resume();
    if (mounted && _session.isSolo && _session.locked) await _startTurn();
    if (mounted && (_coach?.skipsAtOnce ?? false)) await _skipAhead();
  }

  void _openOnline() {
    if (!mounted) return;
    final view = _session.view;
    if (view.isMyTurn && _openedTurn != view.turn) {
      _openedTurn = view.turn;
      unawaited(_startTurn());
    } else if (!_hasMap) {
      _hasMap = true;
      final pos =
          view.units.values.firstOrNull?.pos ?? view.ownCities.keys.firstOrNull;
      if (pos != null) _camera.moveTo(_camera.centerOf(pos));
      // Otherwise the report tells them when the turn begins.
      final l = AppLocalizations.of(context);
      _addNews([
        for (final n in _session.notices)
          if (n.kind == NoticeKind.said)
            (text: l.notice(n, _session.names), pos: null, unit: null),
      ]);
    }
  }

  /// Shows what the others have just said.
  void _listen(OnlineSession online) {
    final l = AppLocalizations.of(context);
    final fresh = online.info.said.where((s) => s.nr > _heard).toList();
    if (fresh.isEmpty) return;
    _heard = fresh.last.nr;
    _addNews([
      for (final s in fresh)
        if (s.seat != online.info.seat)
          (
            text: l.saidBy(online.names[s.seat], l.phrase(s.phrase)),
            pos: null,
            unit: null,
          ),
    ]);
  }

  @override
  void dispose() {
    _clock?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _session.removeListener(_changed);
    _newsTimer?.cancel();
    if (_saveTimer?.isActive ?? false) {
      _saveTimer!.cancel();
      unawaited(_store().catchError((_) {}));
    }
    _events.cancel();
    _sceneTimer?.cancel();
    _camera.removeListener(_listenSoon);
    _controller.removeListener(_listenSoon);
    music.leaveGame();
    _replay.dispose();
    _coach?.dispose();
    _controller.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------------ Saving

  Future<void> _store() async {
    if ((widget.store, _session) case (
      final store?,
      final LocalSession session,
    )) {
      await store.save(session);
    }
  }

  void _changed() {
    if (_session.isOver && !_endHeard) {
      _endHeard = true;
      final winner = _session.victor;
      final won =
          winner != null && (_online == null || winner == _session.view.player);
      sounds.play(won ? Sound.victory : Sound.defeat);
    }
    if (_online case final online?) {
      setState(() {});
      _listen(online);
      return _openOnline();
    }
    _saveTimer?.cancel();
    if (_session.locked || _session.isOver) {
      _newsTimer?.cancel();
      _news = const [];
      // Old messages are not meant for the next player.
      ScaffoldMessenger.of(context).clearSnackBars();
      unawaited(_save());
    } else {
      _saveTimer = Timer(const Duration(seconds: 1), _save);
    }
    setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _saveTimer?.cancel();
      unawaited(_save());
    }
  }

  Future<void> _save() async {
    try {
      await _store();
    } on Object {
      if (mounted) {
        showMessage(context, AppLocalizations.of(context).saveFailed);
      }
    }
  }

  /// Lets the background sounds follow the map, but not with every frame.
  void _listenSoon() {
    if (_sceneTimer?.isActive ?? false) return;
    _sceneTimer = Timer(const Duration(milliseconds: 400), () {
      // While the device is passed on, nothing may be heard of the map.
      if (_session.locked) return music.showScene(const {});
      music.showScene(landscape(_camera, _session.view));
    });
  }

  // ---------------------------------------------------------------- Messages

  void _showNews(List<GameEvent> events) {
    sounds.playEvents(events, _session.view.player);
    vibrate(vibrationFor(events, _session.view.player));
    _addNews(_describe(events));
  }

  void _addNews(List<ReportLine> lines) {
    if (lines.isEmpty) return;
    _newsTimer?.cancel();
    _newsTimer = Timer(const Duration(seconds: 5), () {
      setState(() => _news = const []);
      // The map may have made room for them.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.preview == null) _camera.settle();
      });
    });
    setState(() => _news = lines.reversed.take(3).toList());
  }

  List<ReportLine> _describe(List<GameEvent> events) {
    final l = AppLocalizations.of(context);
    return [
      for (final e in events)
        if (l.describe(
              e,
              _session.view.player,
              _session.names,
              _session.view.rules,
            )
            case final text?)
          (text: text, pos: positionOf(e), unit: unitOf(e)),
    ];
  }

  /// Shown above the map, where it hides no buttons.
  void _hint(String text) => _addNews([(text: text, pos: null, unit: null)]);

  void _rejected(Violation reason) =>
      _hint(AppLocalizations.of(context).violation(reason));

  void _rallySet() => _hint(AppLocalizations.of(context).rallySet);

  void _airRouteSet() => _hint(AppLocalizations.of(context).airRouteSet);

  void _areaSet() => _hint(AppLocalizations.of(context).areaSet);

  void _noRoom() => _hint(AppLocalizations.of(context).areaFull);

  void _openArea(int id) =>
      _sheet((_) => AreasSheet(controller: _controller, only: id));

  void _openAreas() => _sheet((_) => AreasSheet(controller: _controller));

  void _supplyRouteSet() => _hint(AppLocalizations.of(context).supplyRouteSet);

  void _inspect(int pos) {
    final l = AppLocalizations.of(context);
    final view = _session.view;
    final names = _session.names;
    if (view.sky[pos] case final s?) {
      _hint(
        (s.reentry ? l.seenInReentry : l.seenInOrbit)(
          l.unitName(s.type),
          names[s.owner],
        ),
      );
    } else if (view.sightings[pos] case final s?) {
      _hint(l.seenInTurn(l.unitName(s.type), names[s.owner], s.turn));
    } else if (_controller.passedBy.where((p) => p.path.last == pos).firstOrNull
        case final p?) {
      _hint(l.evPassed(l.unitName(p.type), names[p.owner]));
    } else if (view.knownCities.containsKey(pos)) {
      _hint(l.cityInfo(view, pos, names));
    } else if (view.ground.isNotEmpty && view.terrain[pos] != null) {
      final ground = view.groundAt(pos);
      final text = [
        if (view.terrain[pos] == Terrain.land ||
            ground == Ground.deep ||
            ground == Ground.waste)
          '${l.groundName(ground)}: ${l.groundEffect(ground, view.rules)}',
        if (view.roads.contains(pos)) l.hasRoad,
        if (view.mines.contains(pos)) l.hasMine,
      ].join(' ');
      if (text.isNotEmpty) _hint(text);
    }
  }

  // ------------------------------------------------------------------ Sheets

  void _openCity(int city) =>
      _sheet((_) => CitySheet(controller: _controller, city: city));

  /// Next to the map if there is room, so that it stays in sight.
  Future<void> _sheet(WidgetBuilder builder) =>
      MediaQuery.orientationOf(context) == Orientation.landscape
      ? showGeneralDialog<void>(
          context: context,
          barrierDismissible: true,
          barrierLabel: MaterialLocalizations.of(context)
              .modalBarrierDismissLabel,
          barrierColor: Colors.black12,
          transitionDuration: const Duration(milliseconds: 180),
          transitionBuilder: (_, animation, _, child) => SlideTransition(
            position: Tween(begin: const Offset(1, 0), end: Offset.zero)
                .animate(
                  CurvedAnimation(parent: animation, curve: Curves.easeOut),
                ),
            child: child,
          ),
          pageBuilder: (context, _, _) => _SideSheet(builder: builder),
        )
      : showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          constraints: BoxConstraints(
            maxWidth: 640,
            maxHeight: MediaQuery.sizeOf(context).height * 0.8,
          ),
          builder: builder,
        );

  List<ReportEntry> _report() {
    final l = AppLocalizations.of(context);
    final me = _session.view.player;
    // One line for each unit, however far it went.
    final ways = {for (final p in _controller.passages) ?p.sighting: p};
    return [
      for (final n in _session.notices)
        (
          group: ReportGroup.important,
          line: (text: l.notice(n, _session.names), pos: null, unit: null),
          built: null,
        ),
      for (final e in _session.report)
        if (e is! EnemySighted)
          for (final line in _describe([e]))
            (
              group: groupOf(e, me),
              line: line,
              built: e is UnitBuilt ? e.type : null,
            )
        else if (ways[e] case final way?)
          (
            group: groupOf(e, me),
            line: (
              text: (way.left ? l.evPassed : l.evSighted)(
                l.unitName(way.type),
                _session.names[way.owner],
              ),
              pos: way.path.last,
              unit: null,
            ),
            built: null,
          ),
    ];
  }

  void _openSettings() => SettingsSheet.open(context);

  void _openPlayers() => _sheet((_) => PlayersSheet(session: _online!));

  void _openMessages() => _sheet((_) => MessagesSheet(session: _online!));

  /// Null unless there is somebody to talk to.
  VoidCallback? get _messages =>
      _online?.hasCompany ?? false ? _openMessages : null;

  int? get _gaveUp => switch (_session) {
    LocalSession(:final gaveUp) => gaveUp,
    _ => null,
  };

  /// Null while the game goes on, also if only this player is out.
  VoidCallback? get _review => switch (_session) {
    OnlineSession(:final info) =>
      info.status == GameStatus.finished ? _openReview : null,
    _ => _session.isOver ? _openReview : null,
  };

  Future<Review?> _fetchReview() async => switch (_session) {
    LocalSession(:final review) => review,
    OnlineSession(:final server, :final ticket) => await request(
      context,
      server,
      (api) => api.review(ticket),
    ),
    _ => null,
  };

  ({int turn, int player})? get _handover => switch (_gaveUp) {
    final turn? => (turn: turn, player: _session.view.player),
    null => null,
  };

  Future<void> _openReview({bool autoplay = false}) async {
    final review = await _fetchReview();
    if (review == null || !mounted) return;
    await ReviewScreen.open(
      context,
      review,
      _session.names,
      player: _session.view.player,
      gaveUp: _handover,
      autoplay: autoplay,
    );
  }

  /// Only the own numbers until the game is over for everybody.
  Future<void> _openStats() async {
    final view = _session.view;
    var records = {view.player: ?view.record};
    if (_review != null) {
      final review = await _fetchReview();
      if (review == null || !mounted) return;
      if (review.records.isNotEmpty) records = review.records.asMap();
    }
    await StatsScreen.open(
      context,
      records: records,
      names: _session.names,
      player: view.player,
      gaveUp: _handover,
    );
  }

  GameConfig? get _config => switch (_session) {
    LocalSession(:final config) => config,
    _ => null,
  };

  /// Another game like this one. The screen that opened this one starts it.
  Future<void> _playAgain() async {
    final l = AppLocalizations.of(context);
    final session = _session as LocalSession;
    final answer = await ask(
      context,
      title: l.playAgain,
      text: l.playAgainHint,
      action: l.newMap,
      other: l.sameMap,
    );
    if (answer == Answer.cancel || !mounted) return;
    final next = await startGame(
      session.config!,
      names: session.names,
      computers: session.computers,
      sameMap: answer == Answer.other,
    );
    if (!mounted) return next?.dispose();
    if (next == null) return showMessage(context, l.mapFailed);
    Navigator.pop(context, next);
  }

  void _openReport() {
    final fights = attacksOn(_session.view.player, _session.report);
    _sheet(
      (_) => ReportSheet(
        entries: _report(),
        placeOf: (line) {
          final view = _session.view;
          final place = AppLocalizations.of(context).place(view, line.pos!);
          final city = cityNear(view, line.pos!);
          // Not again what the line says anyway.
          return city != null && line.text.contains(cityName(city))
              ? null
              : place;
        },
        onShow: (line) => _controller.show(line.pos!, unit: line.unit),
        onReplay: fights.isEmpty ? null : () => _showFights(fights),
      ),
    );
  }

  void _openUnits() => _sheet((_) => UnitList(_controller));

  void _openCities() => _sheet((_) => CityList(_controller));

  Future<void> _resign() async {
    final l = AppLocalizations.of(context);
    // Whoever plays with others leaves the game to them.
    final alone = switch (_session) {
      final LocalSession s => s.isSolo,
      final OnlineSession s => s.isLastHuman,
      _ => false,
    };
    final answer = await ask(
      context,
      title: l.resign,
      text: [
        l.resignQuestion,
        if (alone) l.playOutHint,
        if (alone && _online != null) l.playOutOnline,
      ].join('\n\n'),
      other: alone ? l.playOut : null,
      action: l.resign,
    );
    if (answer == Answer.action) await _controller.send(const Resign());
    if (answer != Answer.other || !mounted) return;
    switch (_session) {
      case final LocalSession s:
        if (await _playOut(s) && mounted) await _openReview(autoplay: true);
      case final OnlineSession s:
        await _takeHome(s);
    }
  }

  /// Fetches an online game and plays it to its end here. Only then the player
  /// has given up on the server as well.
  Future<void> _takeHome(OnlineSession online) async {
    final state = await request(
      context,
      online.server,
      (api) => api.takeHome(online.ticket),
    );
    if (state == null || !mounted) return;
    final me = online.info.seat;
    final home = LocalSession.start(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      names: online.names,
      computers: [
        for (final (i, s) in online.info.seats.indexed)
          i == me ? null : levelOf(s.kind),
      ],
      state: state,
    );
    if (!await _playOut(home) || !mounted) return home.dispose();
    try {
      await widget.saves?.save(home);
    } on Object catch (e) {
      debugPrint('Game not saved: $e');
    }
    // Without a connection the game stays open on the server for now.
    unawaited(online.send(const Resign()));
    final review = home.review!;
    final turn = home.gaveUp!;
    home.dispose();
    if (!mounted) return;
    await ReviewScreen.open(
      context,
      review,
      online.names,
      player: me,
      gaveUp: (turn: turn, player: me),
      autoplay: true,
    );
  }

  /// Computers play the rest. Returns whether they came to an end.
  Future<bool> _playOut(LocalSession session) => _whilePlaying(
    session,
    (l) => (title: l.playingOut, stop: l.cancel),
    session.playOut,
  );

  /// In a guided game, a computer moves until there is something to learn.
  Future<void> _skipAhead() async {
    final session = _session;
    final coach = _coach;
    if (session is! LocalSession || coach == null || !coach.canSkip) return;
    final from = session.turn;
    final found = await _whilePlaying(
      session,
      (l) => (title: l.skipping, stop: l.skipStop),
      coach.skip,
    );
    if (!mounted || session.isOver) return;
    final pos =
        _controller.selected?.pos ??
        coach.place ??
        session.view.ownCities.keys.firstOrNull;
    if (pos != null) _controller.onFocus?.call(pos, center: true);
    final l = AppLocalizations.of(context);
    if (session.turn > from) {
      final to = session.turn - 1;
      _hint(from == to ? l.skippedOne(to) : l.skipped(from, to));
    }
    if (!found && session.view.surrenderOffers.isEmpty) _hint(l.skipNothing);
    await _answerSurrender();
  }

  /// Shows which turn it is while [play] runs, and a way to end it.
  Future<bool> _whilePlaying(
    LocalSession session,
    ({String title, String stop}) Function(AppLocalizations l) texts,
    Future<bool> Function({
      required void Function(int turn) onTurn,
      required bool Function() cancelled,
    })
    play,
  ) async {
    final turn = ValueNotifier(session.turn);
    var open = true;
    final dialog = showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final l = AppLocalizations.of(context);
        return AlertDialog(
          title: Text(texts(l).title),
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 24),
              ValueListenableBuilder(
                valueListenable: turn,
                builder: (_, n, _) => Text(l.turnN(n)),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(texts(l).stop),
            ),
          ],
        );
      },
    ).whenComplete(() => open = false);
    final navigator = Navigator.of(context);
    final done = await play(
      onTurn: (n) => turn.value = n,
      cancelled: () => !open,
    );
    if (open && mounted) navigator.pop();
    await dialog;
    turn.dispose();
    return done;
  }

  Future<int?> _chooseShip(List<Unit> ships) {
    final l = AppLocalizations.of(context);
    return showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l.escort),
        children: [
          for (final u in ships)
            ListTile(
              leading: UnitBadge(u.type, colorOf(u.owner)),
              title: Text(l.unitName(u.type)),
              subtitle: _controller.cargoOf(u).isEmpty
                  ? null
                  : Text(
                      l.cargoOf(
                        _controller.loadOf(u),
                        _session.view.rules.capacity(u.type, u.hp),
                      ),
                    ),
              onTap: () => Navigator.pop(context, u.id),
            ),
        ],
      ),
    );
  }

  /// Shows what others did to the player. Any tap or key ends it.
  Future<void> _showFights(List<GameEvent> fights) async {
    _controller.beginReplay(fights);
    await _replay.play(
      fights,
      aim: _controller.aim,
      strike: (fight) {
        _controller.strike(fight);
        sounds.playEvents([fight], _session.view.player);
        vibrate(vibrationFor([fight], _session.view.player));
      },
    );
    if (mounted) _controller.endReplay();
  }

  /// The last opponent has offered to give up. Returns false if the game is
  /// over or the screen gone.
  Future<bool> _answerSurrender() async {
    final offers = _session.view.surrenderOffers;
    if (offers.isEmpty) return true;
    final l = AppLocalizations.of(context);
    final accept = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text(l.surrenderTitle),
          content: Text(l.surrenderText(_session.names[offers.first])),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l.surrenderRefuse),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l.surrenderAccept),
            ),
          ],
        ),
      ),
    );
    if (accept == null || !mounted) return false;
    await _controller.send(AnswerSurrender(accept));
    return mounted && !_session.isOver && !accept;
  }

  void _openManual() => ManualScreen.open(context, rules: _session.view.rules);

  // ------------------------------------------------------------------- Turns

  Future<void> _startTurn() async {
    // While the device is locked there is no map, and the camera is still
    // where the previous player left it.
    final newMap = _session.locked || (_online != null && !_hasMap);
    _hasMap = true;
    final pos = await _controller.startTurn(newMap: newMap);
    // The map must not show the outcome before the fights.
    _controller.beginReplay(attacksOn(_session.view.player, _session.report));
    sounds.play(turnSound(_session.report, _session.view.player));
    vibrate(Vibration.turn);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      if (_session.locked) return _controller.endReplay();
      if (pos != null) {
        newMap
            ? _camera.moveTo(_camera.focusOf(pos))
            : _controller.onFocus?.call(pos);
      }
      if (!await _answerSurrender() || _report().isEmpty) {
        if (mounted) _controller.endReplay();
        return;
      }
      // The report says the same in full.
      setState(() => _news = const []);
      final turn = _session.view.turn;
      final fights = attacksOn(_session.view.player, _session.report);
      if (fights.isNotEmpty) {
        await _showFights(fights);
        if (!mounted ||
            _session.locked ||
            _session.isOver ||
            _session.view.turn != turn) {
          return;
        }
        final back = _controller.selected?.pos ?? pos;
        if (back != null) _controller.onFocus?.call(back);
      }
      _openReport();
    });
  }

  Future<void> _endTurn({bool untilEvent = false}) async {
    final l = AppLocalizations.of(context);
    final w = _controller.warnings;
    final lines = [
      if (w.units > 0) l.warnUnits(w.units),
      if (w.cities > 0) l.warnCities(w.cities),
      if (w.fighters > 0) l.warnFuel(w.fighters),
    ];
    if (lines.isNotEmpty) {
      final answer = await ask(
        context,
        title: l.endTurnQuestion,
        text: lines.join('\n'),
        other: l.show,
        action: l.endTurn,
      );
      if (answer == Answer.other) _controller.showWarning();
      if (answer != Answer.action) return;
    }
    await _controller.endTurn(untilEvent: untilEvent);
    // The next turn begins when the server says so.
    if (_online != null) return;
    if (!mounted || _session.locked || _session.isOver) return;
    // Nobody else had anything to do, so the device stays here.
    if (!_session.isSolo && _describe(_session.report).isEmpty) {
      _addNews([(text: l.yourTurnAgain(_session.turn), pos: null, unit: null)]);
    }
    await _startTurn();
  }

  // ---------------------------------------------------------------- Keyboard

  static final _directions = {
    LogicalKeyboardKey.arrowUp: (0, -1),
    LogicalKeyboardKey.arrowDown: (0, 1),
    LogicalKeyboardKey.arrowLeft: (-1, 0),
    LogicalKeyboardKey.arrowRight: (1, 0),
    LogicalKeyboardKey.numpad8: (0, -1),
    LogicalKeyboardKey.numpad2: (0, 1),
    LogicalKeyboardKey.numpad4: (-1, 0),
    LogicalKeyboardKey.numpad6: (1, 0),
    LogicalKeyboardKey.numpad7: (-1, -1),
    LogicalKeyboardKey.numpad9: (1, -1),
    LogicalKeyboardKey.numpad1: (-1, 1),
    LogicalKeyboardKey.numpad3: (1, 1),
  };

  KeyEventResult _key(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent || _session.locked) {
      return KeyEventResult.ignored;
    }
    if (_replay.isRunning) {
      _replay.stop();
      return KeyEventResult.handled;
    }
    final unit = _controller.selected;
    final direction = _directions[event.logicalKey];
    if (direction != null && unit != null) {
      if (_controller.isSwitching) return KeyEventResult.handled;
      final grid = _session.view.grid;
      final x = grid.x(unit.pos) + direction.$1;
      final y = grid.y(unit.pos) + direction.$2;
      if (x >= 0 && y >= 0 && x < grid.width && y < grid.height) {
        _controller.move(grid.at(x, y));
      }
      return KeyEventResult.handled;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.space:
        _controller.skip();
      case LogicalKeyboardKey.keyN:
        _controller.next();
      case LogicalKeyboardKey.keyS:
        _controller.order(const Sentry());
      case LogicalKeyboardKey.keyE:
        _controller.order(const Explore());
      case LogicalKeyboardKey.keyH:
        if (_controller.canGoHome) _controller.order(const GoHome());
      case LogicalKeyboardKey.keyL:
        if (_controller.canWaitForCargo) _controller.order(const Loading());
      case LogicalKeyboardKey.keyG:
        if (_controller.canEscort) _controller.chooseEscorted();
      case LogicalKeyboardKey.keyP:
        if (_controller.canPatrol) _controller.choosePatrol();
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter
          when _controller.preview != null:
        _controller.go();
      case LogicalKeyboardKey.escape:
        _controller.mode != TapMode.normal || _controller.preview != null
            ? _controller.cancelMode()
            : _controller.deselect();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  // ------------------------------------------------------------------ Layout

  @override
  Widget build(BuildContext context) {
    // While the device is passed on, nothing of the game exists on screen.
    if (_session.locked) {
      if (_session.busy) return const _ThinkingScreen();
      // A single player needs no handover; the turn starts in a moment.
      if (_session.isSolo) return const Scaffold();
      return _HandoverScreen(
        name: _session.names[_session.view.player],
        player: _session.view.player,
        turn: _session.view.turn,
        onStart: _startTurn,
        onManual: _openManual,
      );
    }
    if (_session.isOver && !_resultClosed) {
      final winner = _session.victor;
      final l = AppLocalizations.of(context);
      final view = _session.view;
      return _ResultScreen(
        title: switch (_gaveUp) {
          null => null,
          _ when view.winner == null => l.playedOutOpen,
          _ when view.winner == view.player => l.playedOutWon,
          _ => l.gameWon(_session.names[view.winner!]),
        },
        detail: switch (_gaveUp) {
          null => null,
          final from => l.playedOutDetail(from, view.turn),
        },
        name: winner == null ? null : _session.names[winner],
        color: colorOf(winner ?? _session.view.player),
        turn: _session.view.turn,
        eliminated: _online != null,
        onAgain: _config == null ? null : _playAgain,
        onShowMap: () => setState(() => _resultClosed = true),
        onReview: _review,
        onStats: _openStats,
        onMessages: _messages,
        onManual: _openManual,
      );
    }
    final wide = MediaQuery.orientationOf(context) == Orientation.landscape;
    final map = Stack(
      children: [
        Positioned.fill(
          child: MapView(controller: _controller, camera: _camera),
        ),
        ListenableBuilder(
          listenable: _camera,
          builder: (_, child) {
            final left = _camera.cornerIsLeft();
            return Positioned(
              left: left ? 8 : null,
              right: left ? null : 8,
              bottom: 8,
              child: child!,
            );
          },
          child: Overview(controller: _controller, camera: _camera),
        ),
        Positioned(
          left: 8,
          right: 8,
          top: 8,
          child: _newsList(wide ? null : _lessons()),
        ),
        if (!(_online?.online ?? true))
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Material(
              color: Theme.of(context).colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  AppLocalizations.of(context).connectionLost,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        if (_session.busy)
          const Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: LinearProgressIndicator(),
          ),
      ],
    );
    final panel = UnitPanel(
      controller: _controller,
      onEndTurn: _endTurn,
      onFastForward: () => _endTurn(untilEvent: true),
      wide: wide,
      above: wide ? _lessons() : null,
      onMessages: _messages,
      onReview: _review,
    );
    return ListenableBuilder(
      listenable: Listenable.merge([_controller, _replay]),
      // Going back first ends whatever is being chosen on the map.
      builder: (_, child) {
        final choosing =
            _replay.isRunning ||
            _controller.mode != TapMode.normal ||
            _controller.preview != null;
        return PopScope(
          canPop: !choosing,
          onPopInvokedWithResult: (popped, _) {
            if (popped) return;
            _replay.isRunning ? _replay.stop() : _controller.cancelMode();
          },
          child: child!,
        );
      },
      child: Focus(
        autofocus: true,
        onKeyEvent: _key,
        child: Stack(
          children: [
            Positioned.fill(
              child: Scaffold(
                appBar: _appBar(),
                body: SafeArea(
                  child: wide
                      ? Row(
                          children: [
                            Expanded(child: map),
                            Container(
                              width: _sideWidth,
                              height: double.infinity,
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainer,
                              child: panel,
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            Expanded(child: map),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight:
                                    MediaQuery.sizeOf(context).height * 0.55,
                              ),
                              child: panel,
                            ),
                          ],
                        ),
                ),
              ),
            ),
            Positioned.fill(
              child: ReplayOverlay(
                _replay,
                describe: (e) => _describe([e]).firstOrNull?.text ?? '',
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _appBar() {
    final l = AppLocalizations.of(context);
    final view = _session.view;
    return AppBar(
      toolbarHeight: 48,
      titleSpacing: 0,
      leadingWidth: 44,
      title: Row(
        children: [
          PlayerFlag(view.player, onDark: true),
          const SizedBox(width: 8),
          Expanded(
            // The flag shows whose side it is if there is no room for a name.
            child: switch (_online?.timeLeft) {
              final left? when view.isMyTurn => _Title(
                '${l.turnN(view.turn)} · ${l.timeLeft(left)}',
                short: l.timeLeft(left),
              ),
              _ => _Title(
                '${_session.names[view.player]} · ${l.turnN(view.turn)}',
                short: l.turnN(view.turn),
              ),
            },
          ),
        ],
      ),
      actions: [
        // Close together, so the title keeps its room on small phones.
        IconButton(
          icon: const Icon(Icons.military_tech),
          tooltip: l.units,
          visualDensity: VisualDensity.compact,
          onPressed: _openUnits,
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.location_city),
          tooltip: l.cities,
          onPressed: _openCities,
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.select_all),
          tooltip: l.areas,
          onPressed: _openAreas,
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.article_outlined),
          tooltip: l.report,
          onPressed: _openReport,
        ),
        PopupMenuButton<VoidCallback>(
          onSelected: (action) => action(),
          itemBuilder: (_) => [
            if (_online != null)
              PopupMenuItem(value: _openPlayers, child: Text(l.players)),
            if (_messages case final open?)
              PopupMenuItem(value: open, child: Text(l.messages)),
            if (_review case final open?)
              PopupMenuItem(value: open, child: Text(l.review)),
            PopupMenuItem(value: _openStats, child: Text(l.stats)),
            PopupMenuItem(value: _openManual, child: Text(l.manual)),
            if (_coach case final coach? when !_session.isOver)
              CheckedPopupMenuItem(
                value: coach.toggle,
                checked: coach.on,
                child: Text(l.hints),
              ),
            PopupMenuItem(value: _openSettings, child: Text(l.settings)),
            if (view.isMyTurn)
              CheckedPopupMenuItem(
                value: () => _controller.send(SetAutoCargo(!view.autoCargo)),
                checked: view.autoCargo,
                child: Text(l.autoCargo),
              ),
            if (view.isMyTurn)
              PopupMenuItem(value: _resign, child: Text(l.resign)),
          ],
        ),
      ],
    );
  }

  Widget? _lessons() => switch (_coach) {
    null => null,
    final coach => LessonCard(
      coach,
      onShow: (pos) => _controller.onFocus?.call(pos, center: true),
      onSkip: _skipAhead,
    ),
  };

  Widget _newsList(Widget? lessons) => Column(
    key: _newsKey,
    children: [
      ?lessons,
      for (final line in _news)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Material(
            color: Colors.black.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: line.pos == null
                  ? null
                  : () => _controller.show(line.pos!, unit: line.unit),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Text(
                  line.text,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

/// A title that says less rather than being cut off.
class _Title extends StatelessWidget {
  const _Title(this.text, {required this.short});
  final String text;
  final String short;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium
        ?.copyWith(color: paper);
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: TextDirection.ltr,
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout();
        final fits = painter.width <= constraints.maxWidth;
        painter.dispose();
        return Text(
          fits ? text : short,
          semanticsLabel: text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        );
      },
    );
  }
}

/// Hides the map between two humans while the computers move.
class _ThinkingScreen extends StatelessWidget {
  const _ThinkingScreen();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: _Centered([
      const CircularProgressIndicator(),
      const SizedBox(height: 24),
      Text(AppLocalizations.of(context).computerThinking),
    ]),
  );
}

class _HandoverScreen extends StatelessWidget {
  const _HandoverScreen({
    required this.name,
    required this.player,
    required this.turn,
    required this.onStart,
    required this.onManual,
  });

  final String name;
  final int player;
  final int turn;
  final VoidCallback onStart;
  final VoidCallback onManual;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: _Centered([
        PlayerFlag(player, size: 72),
        const SizedBox(height: 24),
        Text(l.passDevice, style: text.titleMedium),
        Text(name, style: text.displaySmall, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(l.turnN(turn)),
        const SizedBox(height: 40),
        FilledButton(
          onPressed: onStart,
          style: FilledButton.styleFrom(minimumSize: const Size(220, 56)),
          child: Text(l.startTurn),
        ),
        const SizedBox(height: 12),
        TextButton(onPressed: onManual, child: Text(l.manual)),
        TextButton(
          onPressed: () => Navigator.maybePop(context),
          child: Text(l.backToMenu),
        ),
      ]),
    );
  }
}

/// How much the panel next to the map takes, and what is opened over it.
const _sideWidth = 320.0;

/// A list or a city in place of the panel.
class _SideSheet extends StatelessWidget {
  const _SideSheet({required this.builder});
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: SizedBox(
      width: _sideWidth + MediaQuery.paddingOf(context).right,
      height: double.infinity,
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        elevation: 8,
        child: SafeArea(
          left: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Builder(builder: builder),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _ResultScreen extends StatelessWidget {
  const _ResultScreen({
    this.title,
    this.detail,
    required this.name,
    required this.color,
    required this.turn,
    required this.eliminated,
    required this.onShowMap,
    required this.onManual,
    required this.onStats,
    this.onAgain,
    this.onReview,
    this.onMessages,
  });

  /// Shown instead of the usual texts.
  final String? title;
  final String? detail;

  /// Whether a defeat concerns only this player, not all humans.
  final bool eliminated;

  /// Null if no human won.
  final String? name;
  final Color color;
  final int turn;
  final VoidCallback onShowMap;
  final VoidCallback onManual;
  final VoidCallback onStats;

  /// Null if it is not known how the game began.
  final VoidCallback? onAgain;
  final VoidCallback? onReview;
  final VoidCallback? onMessages;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: _Centered([
        Icon(
          name == null ? Icons.flag : Icons.emoji_events,
          size: 72,
          color: color,
        ),
        const SizedBox(height: 24),
        Text(
          title ?? (name == null ? l.defeat : l.gameWon(name!)),
          style: text.displaySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          detail != null
              ? detail!
              : name != null
              ? l.gameWonDetail(turn)
              : eliminated
              ? l.eliminatedDetail
              : l.defeatDetail(turn),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 40),
        if (onAgain case final again?) ...[
          FilledButton.icon(
            onPressed: again,
            style: FilledButton.styleFrom(minimumSize: const Size(220, 56)),
            icon: const Icon(Icons.replay),
            label: Text(l.playAgain),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => Navigator.maybePop(context),
            style: OutlinedButton.styleFrom(minimumSize: const Size(220, 48)),
            child: Text(l.backToMenu),
          ),
        ] else
          FilledButton(
            onPressed: () => Navigator.maybePop(context),
            style: FilledButton.styleFrom(minimumSize: const Size(220, 56)),
            child: Text(l.backToMenu),
          ),
        const SizedBox(height: 12),
        if (onReview != null)
          TextButton(onPressed: onReview, child: Text(l.review)),
        TextButton(onPressed: onStats, child: Text(l.stats)),
        TextButton(onPressed: onShowMap, child: Text(l.showMap)),
        if (onMessages != null)
          TextButton(onPressed: onMessages, child: Text(l.messages)),
        TextButton(onPressed: onManual, child: Text(l.manual)),
      ]),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered(this.children);
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scenery(
    child: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(children: children),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
