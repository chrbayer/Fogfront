/// Slows down guessing: after [max] entries within [window] a client has to
/// wait.
class Limiter {
  Limiter(this.max, this.window);

  final int max;
  final Duration window;
  final Map<String, List<DateTime>> _entries = {};

  bool isBlocked(String client) {
    _forget(client);
    return (_entries[client]?.length ?? 0) >= max;
  }

  void add(String client) {
    if (_entries.length > 10000) {
      _entries.keys.toList().forEach(_forget);
    }
    (_entries[client] ??= []).add(DateTime.now());
  }

  void _forget(String client) {
    final list = _entries[client];
    if (list == null) return;
    final limit = DateTime.now().subtract(window);
    list.removeWhere((t) => t.isBefore(limit));
    if (list.isEmpty) _entries.remove(client);
  }
}
