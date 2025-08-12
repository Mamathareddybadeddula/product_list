
import '../models/product.dart';
import '../services/cache_service.dart';
import '../services/api_service.dart';

enum DataSource { cache, network }

class ProductFetchResult {
  final List<Product> products;
  final DataSource source;
  final String? error;

  ProductFetchResult({
    required this.products,
    required this.source,
    this.error,
  });
}

class ProductRepository {
  final CacheService _cacheService = CacheService();
  final ApiService _apiService = ApiService();

  Stream<ProductFetchResult> getProducts() async* {
    // Step 1: Check cache first
    final cachedProducts = _cacheService.getCachedProducts();

    if (cachedProducts != null && cachedProducts.isNotEmpty) {
      yield ProductFetchResult(
        products: cachedProducts,
        source: DataSource.cache,
      );
    }

    // Step 2: Fetch from network if cache is stale or empty
    if (_cacheService.isCacheStale() || cachedProducts == null || cachedProducts.isEmpty) {
      try {
        final networkProducts = await _apiService.fetchProducts();

        // Update cache with fresh data
        _cacheService.cacheProducts(networkProducts);

        yield ProductFetchResult(
          products: networkProducts,
          source: DataSource.network,
        );
      } catch (error) {
        // If network fails and we have cached data, continue with cached data
        if (cachedProducts != null && cachedProducts.isNotEmpty) {
          yield ProductFetchResult(
            products: cachedProducts,
            source: DataSource.cache,
            error: error.toString(),
          );
        } else {
          // No cached data and network failed
          yield ProductFetchResult(
            products: [],
            source: DataSource.network,
            error: error.toString(),
          );
        }
      }
    }
  }

  Future<void> refreshProducts() async {
    try {
      final products = await _apiService.fetchProducts();
      _cacheService.cacheProducts(products);
    } catch (error) {
      rethrow;
    }
  }

  void clearCache() {
    _cacheService.clearCache();
  }

  bool get isCacheStale => _cacheService.isCacheStale();
  DateTime? get lastCacheTime => _cacheService.lastCacheTime;
}







