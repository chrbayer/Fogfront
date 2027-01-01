import 'dart:convert';

import 'store.dart';

/// What the operator can do about maps, scenarios and campaigns that were
/// passed on by link. Works next to the running server. False if [arguments]
/// make no sense; then it tells which do.
bool manageWorks(
  String database,
  List<String> arguments, [
  void Function(String line) write = print,
]) {
  final store = Store(database);
  try {
    switch (arguments) {
      case ['--works']:
        final works = store.allWorks;
        for (final w in works) {
          write(
            '${w.code}  ${w.status.name.padRight(8)}  '
            'last used ${w.used.toIso8601String().substring(0, 10)}  '
            '${_title(w)}',
          );
        }
        write(
          '${works.length} works, '
          '${works.where((w) => w.status == WorkStatus.reported).length} '
          'reported',
        );
        return true;
      case [
        final command && ('--show-work' || '--allow-work' || '--delete-work'),
        final code,
      ]:
        final work = store.findWork(code);
        if (work == null) {
          write('There is no work $code');
          return false;
        }
        switch (command) {
          case '--show-work':
            write('${work.code}  ${work.status.name}');
            _texts(jsonDecode(work.work)).map(_plain).forEach(write);
          case '--allow-work':
            store.setWorkStatus(code, WorkStatus.allowed);
            write('$code can be opened again');
          case '--delete-work':
            store.deleteWork(code);
            write('$code is deleted');
        }
        return true;
    }
  } finally {
    store.close();
  }
  write('Use --works, or --show-work, --allow-work or --delete-work CODE');
  return false;
}

String _title(SharedWork work) {
  final json = jsonDecode(work.work) as Map<String, dynamic>;
  final name = json['kind'] == 'campaign'
      ? json['name']
      : ((json['drafts'] as List).first as Map)['name'];
  return _plain('${json['kind']} "$name"');
}

/// Strangers have written it: nothing in it may control the terminal.
String _plain(String text) =>
    text.replaceAll(RegExp(r'\p{C}+', unicode: true), ' ');

/// Everything that somebody has written, which is all there is to object to, and
/// a few names of the program.
Iterable<String> _texts(Object? json, [String name = '']) sync* {
  switch (json) {
    case final String text when text.isNotEmpty && name != 'map':
      yield name.isEmpty ? '  $text' : '  $name: $text';
    case final List<dynamic> list:
      for (final e in list) {
        yield* _texts(e);
      }
    case final Map<String, dynamic> map:
      for (final e in map.entries) {
        yield* _texts(e.value, e.key);
      }
  }
}
