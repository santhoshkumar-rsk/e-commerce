
import 'package:dio/dio.dart';
import 'package:e_commerce/models/products_model.dart';

class ProductsRepository {
  final Dio _dio = Dio(BaseOptions(baseUrl: 'https://fakestoreapi.com'));

  Future<List<Product>> getProducts() async {
    final resp = await _dio.get('/products');
    final data = resp.data as List;
    return data.map((e) => Product.fromJson(e)).toList();
  }

  Future<List<String>> getCategories() async {
    final resp = await _dio.get('/products/categories');
    final data = resp.data as List;
    return data.map((e) => e.toString()).toList();
  }

  Future<List<Product>> getPrdsByCategory(String category) async {
    final resp = await _dio.get('/products/category/$category');
    final data = resp.data as List;
    return data.map((e) => Product.fromJson(e)).toList();
  }
}