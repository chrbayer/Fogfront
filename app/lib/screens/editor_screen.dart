import 'dart:async';
import 'dart:convert';

import 'package:empire_core/empire_core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../frame.dart';
import '../l10n/app_localizations.dart';
import '../map/camera.dart';
import '../map/glyphs.dart';
import '../map/overview.dart';
import '../map/terrain_art.dart';
import '../session/campaign.dart';
import '../session/new_session.dart';
import '../session/save_store.dart';
import '../session/workshop.dart';
import '../sound/landscape.dart';
import '../sound/music.dart';
import '../texts.dart';
import '../theme.dart';
import 'campaign_screen.dart';
import 'draft_form.dart';
import 'draft_view.dart';
import 'field_sheet.dart';
import 'game_screen.dart';
import 'manual_screen.dart';

enum _Tool { look, ground, city, unit, erase }

/// What the brush can put on the ground besides land.
const _road = '/', _oil = 'o';

/// Draws the map of a scenario or of ordinary games, and puts cities and units
/// on it. Every change is kept at once.
class EditorScreen extends StatefulWidget {
  const EditorScreen(this.store, this.work, this.draft, {super.key});
  final SaveStore store;
  final OwnWork work;

  /// One of [work].
  final Draft draft;

  static Future<void> open(
    BuildContext context,
    SaveStore store,
    OwnWork work,
    Draft draft,
  ) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => EditorScreen(store, work, draft)),
  );

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late Draft _draft = widget.draft;
  late PlayerView _view = viewOf(_draft);
  late MapCamera _camera = MapCamera(_view.grid);
  final _art = TerrainArt();

  /// Earlier and undone states, as text.
  final List<String> _before = [], _after = [];
  static const _steps = 60;

  _Tool _tool = _Tool.look;
  String _letter = Draft.land;
  int _brush = 1;
  int? _cityOwner;
  int _unitOwner = 0;
  UnitType _type = UnitType.army;
  Field? _selected;

  /// The goal when the editor was opened.
  late final String _tasks = _draft.tasks;
  Timer? _saving, _sceneTimer;

  bool get _isMap => widget.work.kind == WorkKind.map;

  @override
  void initState() {
    super.initState();
    // Whoever begins with nothing but water wants to draw.
    if (_draft.cells.every((c) => c == Draft.sea)) _tool = _Tool.ground;
    _tasks;
    music.enterMap(this);
    _camera.addListener(_listenSoon);
    _listenSoon();
  }

  @override
  void dispose() {
    if (_saving?.isActive ?? false) unawaited(_store());
    _saving?.cancel();
    if (_tasks != _draft.tasks) {
      // The stars were for something else.
      unawaited(widget.store.campaign.forget([OwnMission(_draft)]));
    }
    _sceneTimer?.cancel();
    music.leaveMap(this);
    _camera.dispose();
    _art.dispose();
    super.dispose();
  }

  Future<void> _store() => widget.store.workshop.save(widget.work);

  // --------------------------------------------------------------- Changes

  String _text() => jsonEncode(_draft.toJson());

  void _remember() {
    _before.add(_text());
    if (_before.length > _steps) _before.removeAt(0);
    _after.clear();
  }

  /// Does [change] so that it can be taken back.
  void _change(VoidCallback change) {
    _remember();
    change();
    _changed();
  }

  /// Has to follow after each change.
  void _changed() {
    final lost = _draft.tidy();
    if (lost > 0) {
      showMessage(context, AppLocalizations.of(context).unitsDropped(lost));
    }
    _show();
  }

  void _show() {
    _saving?.cancel();
    _saving = Timer(const Duration(milliseconds: 700), _store);
    setState(() {
      _view = viewOf(_draft);
      final grid = _camera.grid;
      if (grid.width != _draft.width || grid.height != _draft.height) {
        _camera.dispose();
        _camera = MapCamera(_view.grid)..addListener(_listenSoon);
        _selected = null;
      }
    });
    _listenSoon();
  }

  /// Once map and finger rest, the country on screen is heard, softer than in
  /// a game: drawing takes long.
  void _listenSoon() {
    _sceneTimer?.cancel();
    _sceneTimer = Timer(const Duration(milliseconds: 400), () {
      if (_camera.size.isEmpty) return;
      music.showScene(this, landscape(_camera, _view), loudness: 0.5);
    });
  }

  void _restore(List<String> from, List<String> to) {
    if (from.isEmpty) return;
    to.add(_text());
    final draft = Draft.fromJson(
      jsonDecode(from.removeLast()) as Map<String, dynamic>,
    );
    final drafts = widget.work.drafts;
    drafts[drafts.indexOf(_draft)] = draft;
    _draft = draft;
    _show();
  }

  void _undo() => _restore(_before, _after);
  void _redo() => _restore(_after, _before);

  // --------------------------------------------------------------- Drawing

  /// Whether a finger draws instead of moving the map.
  bool get _draws => _tool == _Tool.ground || _tool == _Tool.erase;

  int _fingers = 0;

  /// Two fingers move the map, until all are gone again.
  bool _moves = false;
  Offset _down = Offset.zero;
  DateTime _downAt = DateTime.now();
  Field? _last;
  double _scale = 1;

  /// Whether the stroke that is being drawn has changed anything.
  bool _drawing = false;

  Field? _fieldAt(Offset screen) => switch (_camera.posAt(screen)) {
    final pos? => _draft.at(pos),
    null => null,
  };

  void _pointerDown(PointerDownEvent e) {
    _fingers++;
    if (_fingers == 1) {
      _moves = false;
      _down = e.localPosition;
      _downAt = DateTime.now();
      return;
    }
    // The first finger was not meant to draw.
    if (_drawing &&
        DateTime.now().difference(_downAt) <
            const Duration(milliseconds: 400)) {
      _undo();
      _after.clear();
    }
    _drawing = false;
    _moves = true;
  }

  void _pointerUp() {
    _fingers = _fingers > 0 ? _fingers - 1 : 0;
    if (_fingers == 0) _drawing = false;
  }

  void _scaleStart(ScaleStartDetails d) {
    _scale = 1;
    if (!_draws || _moves || d.pointerCount > 1) return;
    _remember();
    _drawing = true;
    _last = _fieldAt(_down);
    if (_last case final f?) _drawAt(f);
    _show();
  }

  void _scaleUpdate(ScaleUpdateDetails d) {
    if (!_draws || _moves) {
      if (d.focalPointDelta != Offset.zero) _camera.pan(d.focalPointDelta);
      if (d.scale != _scale) {
        _camera.zoom(d.scale / _scale, d.localFocalPoint);
        _scale = d.scale;
      }
      return;
    }
    if (!_drawing) return;
    final to = _fieldAt(d.localFocalPoint);
    if (to == null || to == _last) return;
    final from = _last ?? to;
    // Fast fingers leave no gaps.
    final steps = [
      (to.$1 - from.$1).abs(),
      (to.$2 - from.$2).abs(),
    ].reduce((a, b) => a > b ? a : b);
    for (var i = 1; i <= steps; i++) {
      _drawAt((
        from.$1 + ((to.$1 - from.$1) * i / steps).round(),
        from.$2 + ((to.$2 - from.$2) * i / steps).round(),
      ));
    }
    _last = to;
    _show();
  }

  void _scaleEnd(ScaleEndDetails d) {
    if (!_drawing) return;
    _drawing = false;
    _changed();
  }

  void _drawAt(Field at) {
    final reach = _brush ~/ 2;
    for (var y = at.$2 - reach; y <= at.$2 + reach; y++) {
      for (var x = at.$1 - reach; x <= at.$1 + reach; x++) {
        final f = (x, y);
        if (!_draft.contains(f)) continue;
        // Large brushes are round.
        final dx = x - at.$1, dy = y - at.$2;
        if (_brush > 3 && dx * dx + dy * dy > reach * reach + 1) continue;
        if (_tool == _Tool.erase) {
          _eraseAt(f);
          continue;
        }
        // Cities only go with the eraser, as they take more work.
        if (_draft.isCity(f)) continue;
        switch (_letter) {
          case _road:
            _draft.roads.add(f);
          case _oil:
            _draft.resources.add(f);
          case final letter:
            _draft.paint(f, letter);
            if (letter == Draft.sea) {
              _draft.roads.remove(f);
            }
        }
      }
    }
  }

  /// What lies on top goes first.
  void _eraseAt(Field f) {
    final units = _draft.units.length;
    _draft.units.removeWhere((u) => u.field == f);
    if (_draft.units.length < units) return;
    if (_draft.isCity(f)) return _draft.paint(f, Draft.land);
    if (_draft.resources.remove(f)) return;
    _draft.roads.remove(f);
  }

  void _tap(Offset screen) {
    final f = _fieldAt(screen);
    if (f == null) return;
    switch (_tool) {
      case _Tool.look:
        unawaited(_open(f));
      case _Tool.ground || _Tool.erase:
        _change(() => _drawAt(f));
      case _Tool.city:
        if (_draft.isCity(f) && _draft.ownerOf(f) == _cityOwner) {
          unawaited(_open(f));
          return;
        }
        _change(
          () => _draft.paint(f, _cityOwner == null ? '*' : '$_cityOwner'),
        );
      case _Tool.unit:
        _place(f);
    }
  }

  void _place(Field f) {
    final l = AppLocalizations.of(context);
    // Whoever has room takes others aboard.
    for (final (i, u) in _draft.units.indexed) {
      if (u.field != f || u.owner != _unitOwner) continue;
      if (_draft.isCity(f) && !_draft.rules[_type].goods) continue;
      if (u.cargo != null && u.cargo != _type) continue;
      if (u.count < _draft.roomFor(u.type, _type, u.hp)) {
        return _change(
          () => _draft.units[i] = u.copyWith(
            cargo: () => _type,
            count: u.count + 1,
          ),
        );
      }
    }
    if (_draft.canPlace(_unitOwner, _type, f)) {
      return _change(() => _draft.units.add(Setup(_unitOwner, _type, f)));
    }
    if (_draft.units.any((u) => u.field == f)) {
      unawaited(_open(f));
      return;
    }
    showMessage(
      context,
      _draft.units.length >= Draft.maxUnits
          ? l.tooManyUnits(Draft.maxUnits)
          : l.unitNotHere(l.unitName(_type)),
    );
  }

  Future<void> _open(Field f) async {
    if (!_draft.isCity(f) && !_draft.units.any((u) => u.field == f)) {
      return setState(() => _selected = null);
    }
    setState(() => _selected = f);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => FieldSheet(
        draftOf: () => _draft,
        field: f,
        kind: widget.work.kind,
        change: _change,
      ),
    );
    if (mounted) setState(() => _selected = null);
  }

  // ----------------------------------------------------------------- Pages

  Future<void> _settings() async {
    _remember();
    final before = _before.last;
    await DraftForm.open(context, widget.work.kind, _draft);
    if (!mounted) return;
    if (_text() == before) {
      _before.removeLast();
    } else {
      _changed();
    }
  }

  Future<void> _resize() async {
    final l = AppLocalizations.of(context);
    final by = await showDialog<_Sides>(
      context: context,
      builder: (_) => _SizeDialog(_draft),
    );
    if (by == null || !mounted) return;
    final units = _draft.units.length, cities = _draft.cities.length;
    _change(
      () => _draft.resize(
        left: by.left,
        top: by.top,
        right: by.right,
        bottom: by.bottom,
      ),
    );
    final lost = units - _draft.units.length + cities - _draft.cities.length;
    if (lost > 0) showMessage(context, l.cutOff(lost));
  }

  /// Plays it without keeping anything.
  Future<void> _try() async {
    final l = AppLocalizations.of(context);
    final problems = _draft.problems(widget.work.kind);
    if (problems.isNotEmpty) return showProblems(context, problems);
    final draft = _draft.copy();
    final session = _isMap
        ? startOwnMap(
            draft,
            names: [
              l.playerN(1),
              for (var i = 1; i < draft.players; i++) l.computerN(i + 1),
            ],
            computers: [
              null,
              for (var i = 1; i < draft.players; i++) draft.level,
            ],
          )
        : beginMission(OwnMission(draft), MissionLevel.normal);
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => GameScreen(session: session)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final name = _draft.name.isEmpty ? l.unnamed : _draft.name;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true): _undo,
        const SingleActivator(LogicalKeyboardKey.keyY, control: true): _redo,
        const SingleActivator(
          LogicalKeyboardKey.keyZ,
          control: true,
          shift: true,
        ): _redo,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            // Small phones leave little room: then it takes two lines.
            title: Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textScaler: MediaQuery.textScalerOf(context)
                  .clamp(maxScaleFactor: 1.2),
              style: MediaQuery.sizeOf(context).width < 500
                  ? display(Theme.of(context).textTheme.titleSmall)
                        .copyWith(height: 1.15, color: paper)
                  : null,
            ),
            titleSpacing: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.undo),
                tooltip: l.undo,
                visualDensity: barDensity(context),
                disabledColor: paper.withValues(alpha: 0.35),
                onPressed: _before.isEmpty ? null : _undo,
              ),
              IconButton(
                icon: const Icon(Icons.redo),
                tooltip: l.redo,
                visualDensity: barDensity(context),
                disabledColor: paper.withValues(alpha: 0.35),
                onPressed: _after.isEmpty ? null : _redo,
              ),
              IconButton(
                icon: const Icon(Icons.play_arrow),
                tooltip: l.tryOut,
                visualDensity: barDensity(context),
                onPressed: _try,
              ),
              IconButton(
                icon: const Icon(Icons.tune),
                tooltip: _isMap ? l.mapSettings : l.missionSettings,
                visualDensity: barDensity(context),
                onPressed: _settings,
              ),
              PopupMenuButton<VoidCallback>(
                onSelected: (action) => action(),
                itemBuilder: (_) => [
                  PopupMenuItem(value: _resize, child: Text(l.changeSize)),
                  PopupMenuItem(
                    value: () =>
                        ManualScreen.open(context, rules: _draft.rules),
                    child: Text(l.manual),
                  ),
                ],
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(child: _map(l)),
                _tools(l),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _map(AppLocalizations l) => LayoutBuilder(
    builder: (context, constraints) {
      final isFirst = _camera.size.isEmpty;
      if (_camera.resize(constraints.biggest)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _camera.resized();
          // The map fills the screen; who draws from nothing begins close by.
          if (isFirst && _draft.cells.any((c) => c != Draft.sea)) {
            _camera.fill();
          }
        });
      }
      return Listener(
        onPointerDown: _pointerDown,
        onPointerUp: (_) => _pointerUp(),
        onPointerCancel: (_) => _pointerUp(),
        onPointerSignal: (e) {
          if (e is PointerScrollEvent) {
            _camera.zoom(e.scrollDelta.dy > 0 ? 0.87 : 1.15, e.localPosition);
          }
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) => _tap(d.localPosition),
          // Whoever draws may take their time before moving.
          onLongPressStart: _draws
              ? null
              : (d) {
                  final f = _fieldAt(d.localPosition);
                  if (f != null) _open(f);
                },
          onScaleStart: _scaleStart,
          onScaleUpdate: _scaleUpdate,
          onScaleEnd: _scaleEnd,
          child: Semantics(
            label: l.mapEditor,
            child: CustomPaint(
              size: Size.infinite,
              painter: DraftPainter(
                _draft,
                _view,
                _art,
                _camera,
                pixelRatio: MediaQuery.devicePixelRatioOf(context),
                isMission: !_isMap,
                selected: _selected,
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _tools(AppLocalizations l) => Material(
    elevation: 8,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
            child: switch (_tool) {
              _Tool.look => _hint(l.lookHint),
              _Tool.ground => _groundPalette(l),
              _Tool.city => _cityPalette(l),
              _Tool.unit => _unitPalette(l),
              _Tool.erase => Row(
                children: [
                  _brushes(l),
                  Expanded(child: _hint(l.eraseHint)),
                ],
              ),
            },
          ),
        ),
        Row(
          children: [
            for (final (tool, icon, label) in [
              (_Tool.look, Icons.pan_tool_alt, l.toolLook),
              (_Tool.ground, Icons.brush, l.toolGround),
              (_Tool.city, Icons.location_city, l.toolCity),
              (_Tool.unit, Icons.directions_boat, l.toolUnit),
              (_Tool.erase, Icons.cleaning_services, l.toolErase),
            ])
              Expanded(
                child: _ToolButton(
                  icon: icon,
                  label: label,
                  selected: _tool == tool,
                  onTap: () => setState(() => _tool = tool),
                ),
              ),
          ],
        ),
      ],
    ),
  );

  Widget _hint(String text) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    child: Text(text, style: Theme.of(context).textTheme.bodySmall),
  );

  Widget _brushes(AppLocalizations l) => IconButton(
    tooltip: l.brushSize(_brush),
    onPressed: () => setState(
      () => _brush = switch (_brush) {
        1 => 3,
        3 => 5,
        5 => 9,
        _ => 1,
      },
    ),
    icon: SizedBox.square(
      dimension: 32,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                width: 2,
              ),
            ),
          ),
          Text('$_brush'),
        ],
      ),
    ),
  );

  Widget _groundPalette(AppLocalizations l) {
    final rules = _draft.rules;
    final letters = [
      (Draft.sea, l.groundSea, const Color(0xFF3E8CB0)),
      (
        Draft.land,
        rules.usesGround ? l.groundClear : l.groundLand,
        const Color(0xFF7DA453),
      ),
      if (rules.usesGround)
        for (final MapEntry(key: ground, value: letter)
            in Draft.letters.entries)
          if (ground != Ground.clear)
            (letter, l.groundName(ground), groundColors[ground]!),
    ];
    return Row(
      children: [
        _brushes(l),
        Expanded(
          child: _Scroller([
            for (final (letter, name, color) in letters)
              _Swatch(
                label: name,
                selected: _letter == letter,
                onTap: () => setState(() => _letter = letter),
                child: ColoredBox(color: color),
              ),
            if (rules.usesGround)
              _Swatch(
                label: l.road,
                selected: _letter == _road,
                onTap: () => setState(() => _letter = _road),
                child: const ColoredBox(
                  color: Color(0xFFB9A27C),
                  child: Icon(Icons.add_road, size: 20, color: Colors.black87),
                ),
              ),
            if (rules.hasEconomy)
              _Swatch(
                label: l.oil,
                selected: _letter == _oil,
                onTap: () => setState(() => _letter = _oil),
                child: const ColoredBox(
                  color: Color(0xFF2B2622),
                  child: Icon(Icons.oil_barrel, size: 20, color: Colors.white),
                ),
              ),
          ]),
        ),
      ],
    );
  }

  int get _sides => _isMap ? GameState.maxPlayers : 2;

  String _sideName(AppLocalizations l, int player) => _isMap
      ? l.playerN(player + 1)
      : player == 0
      ? l.sideYou
      : l.sideOpponent;

  Widget _cityPalette(AppLocalizations l) => _Scroller([
    for (final owner in [null, for (var i = 0; i < _sides; i++) i])
      _Swatch(
        label: owner == null ? l.sideNobody : _sideName(l, owner),
        selected: _cityOwner == owner,
        onTap: () => setState(() => _cityOwner = owner),
        child: CustomPaint(painter: _CityIcon(owner)),
      ),
  ]);

  Widget _unitPalette(AppLocalizations l) {
    final types = [
      for (final t in _draft.rules.types)
        if (!_draft.rules[t].goods) t,
    ];
    if (!types.contains(_type)) _type = types.first;
    return Row(
      children: [
        // One after the other, as there are only few.
        IconButton(
          tooltip: _sideName(l, _unitOwner),
          onPressed: () =>
              setState(() => _unitOwner = (_unitOwner + 1) % _sides),
          icon: SizedBox(
            width: 52,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PlayerFlag(_unitOwner),
                FittedBox(
                  child: Text(
                    _sideName(l, _unitOwner),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: _Scroller([
            for (final t in types)
              _Swatch(
                label: l.unitName(t),
                selected: _type == t,
                onTap: () => setState(() => _type = t),
                child: CustomPaint(painter: _UnitIcon(t, _unitOwner)),
              ),
          ]),
        ),
      ],
    );
  }
}

/// Tells what is missing.
Future<void> showProblems(BuildContext context, List<Problem> problems) =>
    showDialog<void>(
      context: context,
      builder: (context) {
        final l = AppLocalizations.of(context);
        return AlertDialog(
          scrollable: true,
          title: Text(l.notPlayable),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              for (final p in problems)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    const Icon(Icons.error_outline),
                    Expanded(child: Text(l.problem(p))),
                  ],
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.close),
            ),
          ],
        );
      },
    );

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                width: 3,
                color: selected ? scheme.primary : Colors.transparent,
              ),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color),
              FittedBox(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Scroller extends StatelessWidget {
  const _Scroller(this.children);
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(children: children),
  );
}

/// Something to choose from a palette.
class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          width: 66,
          margin: const EdgeInsets.only(right: 4),
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: selected ? scheme.primaryContainer : null,
            border: Border.all(
              width: 2,
              color: selected ? scheme.primary : Colors.transparent,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: SizedBox.square(dimension: 32, child: child),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CityIcon extends CustomPainter {
  const _CityIcon(this.owner);
  final int? owner;

  @override
  void paint(Canvas canvas, Size size) =>
      paintCity(canvas, colorOf(owner), Offset.zero & size, player: owner);

  @override
  bool shouldRepaint(_CityIcon old) => old.owner != owner;
}

class _UnitIcon extends CustomPainter {
  const _UnitIcon(this.type, this.owner);
  final UnitType type;
  final int owner;

  @override
  void paint(Canvas canvas, Size size) => paintUnitBadge(
    canvas,
    type,
    colorOf(owner),
    (Offset.zero & size).deflate(1),
    player: owner,
  );

  @override
  bool shouldRepaint(_UnitIcon old) => old.type != type || old.owner != owner;
}

typedef _Sides = ({int left, int top, int right, int bottom});

/// Adds or takes away fields on each side.
class _SizeDialog extends StatefulWidget {
  const _SizeDialog(this.draft);
  final Draft draft;

  @override
  State<_SizeDialog> createState() => _SizeDialogState();
}

class _SizeDialogState extends State<_SizeDialog> {
  int _left = 0, _top = 0, _right = 0, _bottom = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final width = widget.draft.width + _left + _right;
    final height = widget.draft.height + _top + _bottom;
    final fits =
        width >= Draft.minWidth &&
        width <= Draft.maxWidth &&
        height >= Draft.minHeight &&
        height <= Draft.maxHeight;
    Widget side(String label, int value, ValueChanged<int> onChanged) =>
        NumberRow(
          label: label,
          value: value,
          min: -Draft.maxWidth,
          max: Draft.maxWidth,
          signed: true,
          onChanged: (v) => setState(() => onChanged(v)),
        );
    return AlertDialog(
      scrollable: true,
      title: Text(l.changeSize),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.changeSizeHint),
          const SizedBox(height: 8),
          side(l.sideLeft, _left, (v) => _left = v),
          side(l.sideRight, _right, (v) => _right = v),
          side(l.sideTop, _top, (v) => _top = v),
          side(l.sideBottom, _bottom, (v) => _bottom = v),
          const SizedBox(height: 8),
          Text(
            fits
                ? l.mapFields(width, height)
                : l.sizeLimits(
                    Draft.minWidth,
                    Draft.minHeight,
                    Draft.maxWidth,
                    Draft.maxHeight,
                  ),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: fits ? null : Theme.of(context).colorScheme.error,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: fits
              ? () => Navigator.pop(context, (
                  left: _left,
                  top: _top,
                  right: _right,
                  bottom: _bottom,
                ))
              : null,
          child: Text(l.apply),
        ),
      ],
    );
  }
}
