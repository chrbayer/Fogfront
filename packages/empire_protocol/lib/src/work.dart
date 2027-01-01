import 'package:empire_core/empire_core.dart';
import 'package:turn_frame/turn_frame.dart';

import 'messages.dart';

/// The way to a map, a scenario or a campaign that somebody has put on a
/// server. Nobody finds it without this link.
class WorkLink {
  const WorkLink(this.server, this.code);

  final Uri server;
  final String code;

  /// Much longer than those of games: these links live for years.
  static const codeLength = 12;

  /// Opens in every browser, provided that the server delivers the web app.
  @override
  String toString() => '$server#/work/$code';

  /// For handing over from the browser to the installed app.
  Uri get appUri => Uri(
    scheme: appScheme,
    host: 'open',
    path: '/work/$code',
    queryParameters: {'server': '$server'},
  );

  /// Finds the link in [text], which may be a whole message. [here] is the
  /// address of the running web app, if any.
  static WorkLink? parse(String text, {Uri? here}) {
    for (final word in text.trim().split(RegExp(r'\s+'))) {
      final uri = Uri.tryParse(word);
      if (uri == null) continue;
      final inside = uri.hasFragment ? Uri.tryParse(uri.fragment) : uri;
      final parts = inside?.pathSegments.where((s) => s.isNotEmpty).toList();
      if (parts == null || parts.length != 2 || parts.first != 'work') continue;
      final code = parts.last;
      final server = switch (inside!.queryParameters['server']) {
        final s? => serverAddress(s),
        null when uri.isScheme('http') || uri.isScheme('https') =>
          uri.hasAuthority
              ? serverAddress(uri.removeFragment().toString())
              : null,
        null => here,
      };
      if (server != null && isCode(code)) return WorkLink(server, code);
    }
    return null;
  }

  static bool isCode(String text) =>
      text.length == codeLength && text.split('').every(codeAlphabet.contains);
}

/// Whether [json] looks like something made in the editor. Servers ask this,
/// so that they do not keep just anything for everybody. The app that opens
/// it looks much closer, as it knows the rules for missions.
bool isWork(Object? json) {
  try {
    final work = json as Map<String, dynamic>;
    final drafts = work['drafts'] as List;
    final isCampaign = work['kind'] == 'campaign';
    return work['fogfrontWork'] == 1 &&
        const ['map', 'scenario', 'campaign'].contains(work['kind']) &&
        (isCampaign
            ? drafts.isNotEmpty && drafts.length <= 20
            : drafts.length == 1) &&
        _isPlain({...work, 'drafts': null}) &&
        drafts.every((d) => _isDraft(d as Map<String, dynamic>));
  } on Object {
    return false;
  }
}

bool _isDraft(Map<String, dynamic> draft) {
  final width = draft['width'] as int, height = draft['height'] as int;
  if (width < StartMap.minWidth ||
      width > StartMap.maxWidth ||
      height < StartMap.minHeight ||
      height > StartMap.maxHeight) {
    return false;
  }
  // Throws if it is no map.
  StartMap.unpack(draft['map'] as String, width * height);
  RuleSet.byId(draft['rules'] as String);
  return _isPlain({...draft, 'map': null});
}

/// Short texts and numbers, not nested too deep.
bool _isPlain(Object? json, [int depth = 0]) => switch (json) {
  null || num() || bool() => true,
  String() => json.length <= 1500,
  List() => depth < 6 && json.every((e) => _isPlain(e, depth + 1)),
  Map() =>
    depth < 6 &&
        json.entries.every(
          (e) => '${e.key}'.length <= 20 && _isPlain(e.value, depth + 1),
        ),
  _ => false,
};
