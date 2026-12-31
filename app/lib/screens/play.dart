import 'package:empire_core/empire_core.dart';
import 'package:material_ui/material_ui.dart';

import '../session/game_session.dart';
import '../session/map_code.dart';
import '../session/save_store.dart';
import 'game_screen.dart';
import 'new_game_screen.dart';

/// Shows [session] until the player comes back.
Future<void> playGame(
  BuildContext context,
  SaveStore store,
  LocalSession session,
) async {
  // The end of a game may lead right into the next one.
  LocalSession? next = session;
  while (next != null && context.mounted) {
    final current = next;
    next = await Navigator.push(
      context,
      MaterialPageRoute<LocalSession>(
        builder: (_) => GameScreen(session: current, store: store),
      ),
    );
  }
}

/// The form for a new game on the map from a link; null for all other texts.
Route<void>? mapRoute(String text, SaveStore store) {
  if (!text.contains('map/')) return null;
  final config = MapCode.read(text);
  if (config == null) return null;
  return MaterialPageRoute<void>(builder: (_) => _SharedMap(config, store));
}

class _SharedMap extends StatelessWidget {
  const _SharedMap(this.map, this.store);
  final GameConfig map;
  final SaveStore store;

  @override
  Widget build(BuildContext context) => NewGameScreen(
    map: map,
    onStart: (session) async {
      final navigator = Navigator.of(context);
      final here = ModalRoute.of(context);
      await playGame(context, store, session);
      if (here != null && here.isActive) navigator.removeRoute(here);
    },
  );
}
