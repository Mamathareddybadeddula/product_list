import 'dart:io';

import 'package:flutter/material.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';

enum LoadingState {
  initial,
  loadingFromCache,
  loadingFromNetwork,
  loaded,
  error,
}

class ProductProvider with ChangeNotifier {
  final ProductRepository _repository;

  ProductProvider(this._repository);

  List<Product> _products = [];
  LoadingState _loadingState = LoadingState.initial;
  String? _errorMessage;
  DataSource? _lastDataSource;

  List<Product> get products => _products;
  LoadingState get loadingState => _loadingState;
  String? get errorMessage => _errorMessage;
  DataSource? get lastDataSource => _lastDataSource;

  String get statusText {
    switch (_loadingState) {
      case LoadingState.initial:
        return 'Initializing...';
      case LoadingState.loadingFromCache:
        return 'Loading from cache...';
      case LoadingState.loadingFromNetwork:
        return 'Fetching from network...';
      case LoadingState.loaded:
        if (_lastDataSource == DataSource.cache) {
          return 'Showing cached data - Up-to-date';
        } else {
          return 'Up-to-date';
        }
      case LoadingState.error:
        return 'No Internet Connection';
    }
  }

  Future<void> loadProducts() async {
    _loadingState = LoadingState.loadingFromCache;
    notifyListeners();

    await for (final result in _repository.getProducts()) {
      _products = result.products;

      if (result.source == DataSource.network) {
        _loadingState = LoadingState.loaded;
        _errorMessage = null;
      } else if (result.source == DataSource.cache) {
        _loadingState = LoadingState.loaded;
        if (result.error != null) {
          _errorMessage = "No internet connection. Showing saved data.";
        } else {
          _errorMessage = null;
        }
      }

      notifyListeners();
    }
  }






  Future<void> refreshProducts() async {
    _loadingState = LoadingState.loadingFromNetwork;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.refreshProducts();
      await loadProducts();
    } on SocketException {
      // If no internet connection
      _errorMessage = "No Internet Connection";
      _loadingState = LoadingState.error;
      notifyListeners();
    } catch (error) {
      // Any other error
      _errorMessage = error.toString();
      _loadingState = LoadingState.error;
      notifyListeners();
    }
  }


  void clearCache() {
    _repository.clearCache();
    _products = [];
    _loadingState = LoadingState.initial;
    _errorMessage = null;
    _lastDataSource = null;
    notifyListeners();
  }
}