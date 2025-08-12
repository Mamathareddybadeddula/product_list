import '../models/cache_entry.dart';
import '../models/product.dart';

class CacheService {
  static final CacheService _instance = CacheService._internal();
  factory CacheService() => _instance;
  CacheService._internal();

  CacheEntry<List<Product>>? _productsCache;
  static const Duration _cacheMaxAge = Duration(minutes: 1);

  List<Product>? getCachedProducts() {
    if (_productsCache == null) return null;

    if (_productsCache!.isStale(_cacheMaxAge)) {
      _productsCache = null;
      return null;
    }

    return _productsCache!.data;
  }

  void cacheProducts(List<Product> products) {
    _productsCache = CacheEntry(
      data: products,
      timestamp: DateTime.now(),
    );
  }

  bool isCacheStale() {
    if (_productsCache == null) return true;
    return _productsCache!.isStale(_cacheMaxAge);
  }

  void clearCache() {
    _productsCache = null;
  }

  DateTime? get lastCacheTime => _productsCache?.timestamp;
}