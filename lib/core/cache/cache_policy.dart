final class CachePolicy {
  const CachePolicy(this.freshFor, this.usableFor);
  final Duration freshFor;
  final Duration usableFor;
}

abstract final class CachePolicies {
  static const metrics = CachePolicy(Duration(seconds: 60), Duration(days: 1));
  static const profile = CachePolicy(Duration(minutes: 5), Duration(days: 1));
  static const vocabulary = CachePolicy(
    Duration(minutes: 20),
    Duration(days: 7),
  );
}

enum CacheFreshness { fresh, staleButUsable, missing }

final class CacheEntry<T> {
  const CacheEntry(this.data, this.fetchedAt, {this.invalidated = false});
  final T data;
  final DateTime fetchedAt;
  final bool invalidated;

  CacheFreshness freshness(DateTime now, CachePolicy policy) {
    final age = now.difference(fetchedAt);
    if (age.isNegative || age >= policy.usableFor) {
      return CacheFreshness.missing;
    }
    return !invalidated && age < policy.freshFor
        ? CacheFreshness.fresh
        : CacheFreshness.staleButUsable;
  }
}
