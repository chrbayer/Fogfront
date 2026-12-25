import 'dart:async';

import 'package:empire_protocol/empire_protocol.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'online_store.dart';

/// Notifications for when it is the player's turn and the app is closed.
///
/// All the work is done by the Android part of the app; this only passes on
/// the games and the wishes of the player.
class TurnAlerts extends ChangeNotifier {
  TurnAlerts() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'changed') _read(call.arguments);
    });
  }

  /// Null where there are no such notifications.
  static TurnAlerts? forThisDevice() =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? TurnAlerts()
      : null;

  static const _channel = MethodChannel('fogfront/alerts');

  /// Whether the player wants them.
  bool enabled = false;

  /// Whether Android lets the app show them.
  bool permitted = true;

  /// The app that wakes this one at once, if there is any. Without it, the
  /// servers are only asked from time to time.
  String? service;
  bool _decided = true;
  final Map<String, int> _seen = {};

  bool get active => enabled && permitted;

  void _read(Object? answer) {
    if (answer is! Map) return;
    _decided = answer['decided'] as bool;
    enabled = answer['enabled'] as bool;
    permitted = answer['permitted'] as bool;
    service = answer['service'] as String?;
    notifyListeners();
  }

  Future<void> _call(String method, [Object? arguments]) async {
    try {
      _read(await _channel.invokeMethod<Object?>(method, arguments));
    } on PlatformException catch (e) {
      debugPrint('Notifications: $e');
    }
  }

  Future<void> refresh() => _call('state');
  Future<void> enable() => _call('enable');
  Future<void> disable() => _call('disable');

  /// Asks for permission along with the first game; later the player decides.
  Future<void> setGames(List<OnlineTicket> tickets) async {
    await _call('games', {
      'version': protocolVersion,
      'games': [
        for (final t in tickets) {'server': '${t.server}', 'ticket': t.ticket},
      ],
    });
    await refresh();
    if (tickets.isNotEmpty && !_decided) {
      _decided = true;
      await enable();
    }
  }

  /// A link that came before the app was ready for it. Only to be asked once,
  /// at the start: later ones arrive as routes.
  Future<String?> earlyLink() => _channel.invokeMethod<String>('link');

  /// The player is looking at their turn, so they need not be told any more.
  void seen(String ticket, int turn) {
    if (_seen[ticket] == turn) return;
    _seen[ticket] = turn;
    unawaited(_call('seen', {'ticket': ticket, 'turn': turn}));
  }
}
