import 'legal.dart';

/// Settings from the environment, so they fit into any container setup.
class ServerConfig {
  const ServerConfig({
    this.port = 8080,
    this.database = 'fogfront.db',
    this.web,
    this.password = '',
    this.maxGames = 200,
    this.maxWorks = 1000,
    this.behindProxy = false,
    this.certificate,
    this.key,
    this.localPush = false,
    this.operator,
    this.graceAfterStart = const Duration(hours: 1),
  });

  /// Throws a [FormatException] for values that make no sense.
  factory ServerConfig.fromEnvironment(Map<String, String> env) {
    String? text(String name) => switch (env['FOGFRONT_$name']) {
      null || '' => null,
      final value => value,
    };
    int number(String name, int fallback) {
      final value = text(name);
      if (value == null) return fallback;
      return switch (int.tryParse(value)) {
        final n? when n >= 0 => n,
        _ => throw FormatException('FOGFRONT_$name must be a number: $value'),
      };
    }

    bool flag(String name) => switch (text(name)) {
      null || 'false' || '0' => false,
      'true' || '1' => true,
      final other => throw FormatException(
        'FOGFRONT_$name must be true or false: $other',
      ),
    };

    final certificate = text('TLS_CERT'), key = text('TLS_KEY');
    if ((certificate == null) != (key == null)) {
      throw const FormatException(
        'FOGFRONT_TLS_CERT and FOGFRONT_TLS_KEY belong together',
      );
    }
    final operator = [
      for (final line in (text('OPERATOR') ?? '').split(';'))
        if (line.trim().isNotEmpty) line.trim(),
    ];
    final email = text('EMAIL');
    if (operator.isEmpty != (email == null)) {
      throw const FormatException(
        'FOGFRONT_OPERATOR and FOGFRONT_EMAIL belong together',
      );
    }
    final logDays = number('LOG_DAYS', 0);
    return ServerConfig(
      operator: email == null
          ? null
          : Operator(operator, email, logDays: logDays == 0 ? null : logDays),
      port: number('PORT', 8080),
      database: '${text('DATA') ?? '.'}/fogfront.db',
      web: text('WEB'),
      password: text('PASSWORD') ?? '',
      maxGames: number('MAX_GAMES', 200),
      maxWorks: number('MAX_WORKS', 1000),
      behindProxy: flag('BEHIND_PROXY'),
      localPush: flag('LOCAL_PUSH'),
      certificate: certificate,
      key: key,
    );
  }

  final int port;

  /// File name, or `:memory:` for tests.
  final String database;

  /// Folder with the web app, if it is to be delivered as well.
  final String? web;

  /// Needed to create games and to put maps on the server. Empty if everyone may.
  final String password;

  /// Waiting and running games together.
  final int maxGames;

  /// Maps, scenarios and campaigns passed on by link.
  final int maxWorks;

  /// Whether to believe the client address a proxy reports. Without a proxy
  /// anybody could make one up.
  final bool behindProxy;
  final String? certificate;
  final String? key;

  /// Whether notifications may go through a service in the own network.
  final bool localPush;

  /// Shown in the legal notice and privacy policy; without it there are none.
  final Operator? operator;

  /// Nobody loses a turn because the server was down: this much time is left
  /// at least, unless the limit of the game is shorter.
  final Duration graceAfterStart;
}
