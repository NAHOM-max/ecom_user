import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/product_model.dart';

class ProductRemoteDataSource {
  final Dio _dio;

  ProductRemoteDataSource({Dio? dio}) : _dio = dio ?? Dio();

  Future<ProductsResponse> getProducts({int page = 1, int limit = 40}) async {
    try {

      final response = await _dio.get(
        '${AppConstants.baseUrl}/products',
        queryParameters: {
          'page': page,
          'limit': limit,
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200) {
        return ProductsResponse.fromJson(response.data);
      } else {
        throw Exception('Failed to fetch products: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to fetch products: $e');
    }
  }

  Future<ProductModel?> getProductById(String id) async {
    try {
      final response = await getProducts();
      return response.data.cast<ProductModel?>().firstWhere(
        (product) => product?.id == id,
        orElse: () => null,
      );
    } catch (e) {
      return null;
    }
  }

  String getFullImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return '';
    if (imagePath.startsWith('http')) return imagePath;
    return '${AppConstants.baseUrl}$imagePath';
  }
}