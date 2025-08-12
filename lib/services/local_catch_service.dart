import '../models/cache_entry.dart';
import '../models/product.dart';

class CacheService {
  CacheEntry<List<Product>>? _productsCache;
  static const Duration _maxAge = Duration(minutes: 5);

  List<Product>? getProducts() {
    if (_productsCache == null) return null;
    if (_productsCache!.isStale(_maxAge)) {
      _productsCache = null;
      return null;
    }
    return _productsCache!.data;
  }

  void saveProducts(List<Product> products) {
    _productsCache = CacheEntry(
      data: products,
      timestamp: DateTime.now(),
    );
  }

  bool isStale() {
    if (_productsCache == null) return true;
    return _productsCache!.isStale(_maxAge);
  }

  void clear() {
    _productsCache = null;
  }
}
