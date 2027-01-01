import 'package:empire_core/empire_core.dart';
import 'package:turn_frame/client.dart';

import 'messages.dart';

extension RefusalReason on ServerException {
  ServerError get error => errorByName(reason);
}

/// Requests outside of a running game.
class ServerApi extends FrameApi {
  ServerApi(super.server, {super.client}) : super(version: protocolVersion);

  /// Returns the ticket of the creator.
  Future<String> create(GameRequest request) =>
      takeSeat('create', request.toJson());

  /// Waiting games that anybody may join, the newest first.
  Future<List<OpenGame>> openGames() async => [
    for (final game in (await post('open', {}))['games'] as List)
      OpenGame.fromJson(game as Map<String, dynamic>),
  ];

  /// Null for tickets the server does not know (any more).
  Future<List<GameInfo?>> status(List<String> tickets) async => [
    for (final info
        in (await post('status', {'tickets': tickets}))['games'] as List)
      info == null ? null : GameInfo.fromJson(info as Map<String, dynamic>),
  ];

  /// The whole story of a finished game.
  Future<Review> review(String ticket) async => Review.fromJson(
    (await post('review', {'ticket': ticket}))['review']
        as Map<String, dynamic>,
  );

  /// The whole present state, for playing it to its end elsewhere. Only given
  /// out if there is nobody left to keep something from but computers.
  Future<({GameState state, Map<int, String> places})> takeHome(
    String ticket,
  ) async {
    final answer = await post('takeHome', {'ticket': ticket});
    return (
      state: GameState.fromJson(answer['state'] as Map<String, dynamic>),
      places: placesFromJson(answer['places']),
    );
  }

  /// Puts something made in the editor on the server and returns the code of
  /// its link. Whoever has the [key] can replace it, which keeps the code, and
  /// take it away.
  Future<String> publish(
    Map<String, dynamic> work,
    String key, {
    String password = '',
  }) async =>
      (await post('publish', {
            'work': work,
            'key': key,
            'password': password,
          }))['code']
          as String;

  Future<Map<String, dynamic>> work(String code) async =>
      (await post('work', {'code': code}))['work'] as Map<String, dynamic>;

  Future<void> unpublish(String key) => post('unpublish', {'key': key});

  /// Nobody gets it any more until the operator has looked at it.
  Future<void> report(String code) => post('report', {'code': code});
}
