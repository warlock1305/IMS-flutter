import 'package:dio/dio.dart';

import '../../core/http_client.dart';
import '../common/models.dart';

class ProductsRepository {
  final Dio _dio = ApiClient.I.dio;

  Future<List<ProductDto>> getAll() async {
    final res = await _dio.get('/products/all');
    final list = (res.data['products'] as List<dynamic>? ?? []);
    return list
        .map((e) => ProductDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ProductDto> getById(int id) async {
    final res = await _dio.get('/products/$id');
    return ProductDto.fromJson(res.data['product'] as Map<String, dynamic>);
  }

  Future<void> create({
    required String name,
    required String sku,
    required double price,
    required int stockQuantity,
    required int categoryId,
    String? description,
    List<int>? imageFile,
    String? imageName,
  }) async {
    final formData = FormData.fromMap({
      'name': name,
      'sku': sku,
      'price': price,
      'stockQuantity': stockQuantity,
      'categoryId': categoryId,
      if (description != null) 'description': description,
      // Backend expects 'imageFile' for the image field
      'imageFile': MultipartFile.fromBytes(imageFile!, filename: imageName),
    });

    await _dio.post('/products/add', data: formData);
  }

  Future<void> update({
    required int productId,
    String? name,
    String? sku,
    double? price,
    int? stockQuantity,
    int? categoryId,
    String? description,
    List<int>? imageFile,
    String? imageName,
  }) async {
    final formData = FormData.fromMap({
      'productId': productId,
      if (name != null) 'name': name,
      if (sku != null) 'sku': sku,
      if (price != null) 'price': price,
      if (stockQuantity != null) 'stockQuantity': stockQuantity,
      if (categoryId != null) 'categoryId': categoryId,
      if (description != null) 'description': description,
      // Only send imageFile if a new image is picked
      if (imageFile != null && imageName != null)
        'imageFile': MultipartFile.fromBytes(imageFile, filename: imageName),
    });

    await _dio.put('/products/update', data: formData);
  }

  Future<void> delete(int id) async {
    await _dio.delete('/products/delete/$id');
  }
}
