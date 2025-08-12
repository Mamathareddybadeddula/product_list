// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import '../models/product.dart';
//
// class ApiService {
//   static final ApiService _instance = ApiService._internal();
//   factory ApiService() => _instance;
//   ApiService._internal();
//
//   // Example placeholder API
//   static const String _baseUrl = 'https://fakestoreapi.com/products';
//
//   Future<List<Product>> fetchProducts() async {
//     final response = await http.get(Uri.parse(_baseUrl));
//
//     if (response.statusCode == 200) {
//       final List data = json.decode(response.body);
//       return data.map((json) => Product.fromJson(json)).toList();
//     } else {
//       throw Exception('Failed to fetch products: ${response.statusCode}');
//     }
//   }
// }
import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Use DummyJSON for dynamic product data
  static const String _baseUrl = 'https://dummyjson.com/products';

  Future<List<Product>> fetchProducts() async {
    // Generate a random skip value to get different products on each call
    int skip = Random().nextInt(90); // Adjust max according to product count on API
    final url = '$_baseUrl?limit=10&skip=$skip';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = json.decode(response.body);
      final List productsJson = jsonData['products'];
      return productsJson.map((json) {
        return Product(
          id: json['id'].toString(),
          name: json['title'],
          description: json['description'],
          price: (json['price'] as num).toDouble(),
          imageUrl: json['thumbnail'],
        );
      }).toList();
    } else {
      throw Exception('Failed to fetch products: ${response.statusCode}');
    }
  }
}
