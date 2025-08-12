class CacheEntry<T> {
  final T data;
  final DateTime timestamp;

  CacheEntry({
    required this.data,
    required this.timestamp,
  });

  bool isStale(Duration maxAge) {
    return DateTime.now().difference(timestamp) > maxAge;
  }
}