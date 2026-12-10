/// A per-client sliding window, held in memory.
///
/// It is per instance, so it bounds a burst rather than enforcing a global
/// quota; with at most two instances that is enough for a contact form.
class RateLimiter {
  RateLimiter({
    this.limit = 5,
    this.window = const Duration(minutes: 10),
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  final int limit;
  final Duration window;
  final DateTime Function() _now;
  final _hits = <String, List<DateTime>>{};

  bool allow(String client) {
    final now = _now();
    final cutoff = now.subtract(window);
    final hits = (_hits[client] ?? [])..removeWhere((t) => t.isBefore(cutoff));
    if (hits.length >= limit) {
      _hits[client] = hits;
      return false;
    }
    _hits[client] = hits..add(now);
    if (_hits.length > 10000) _hits.removeWhere((_, v) => v.isEmpty);
    return true;
  }
}
