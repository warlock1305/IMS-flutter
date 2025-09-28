import 'package:dio/dio.dart';
import '../../core/http_client.dart';

class TransactionsRepository {
  final Dio _dio = ApiClient.I.dio;

  Future<List<Map<String, dynamic>>> getAll({int page = 0, int size = 50, String? filter}) async {
    final res = await _dio.get('/transactions/all', queryParameters: {
      'page': page,
      'size': size,
      if (filter != null && filter.isNotEmpty) 'filter': filter,
    });
    final list = (res.data['transactions'] as List<dynamic>? ?? []);
    return list.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> getById(int id) async {
    final res = await _dio.get('/transactions/$id');
    return res.data['transaction'] as Map<String, dynamic>;
  }

  Future<void> purchase({
    required int productId,
    required int quantity,
    int? supplierId,
    String? description,
    String? note,
  }) async {
    await _dio.post('/transactions/purchase', data: {
      'productId': productId,
      'quantity': quantity,
      if (supplierId != null) 'supplierId': supplierId,
      if (description != null) 'description': description,
      if (note != null) 'note': note,
    });
  }

  Future<void> sell({
    required int productId,
    required int quantity,
    String? description,
    String? note,
  }) async {
    await _dio.post('/transactions/sell', data: {
      'productId': productId,
      'quantity': quantity,
      if (description != null) 'description': description,
      if (note != null) 'note': note,
    });
  }

  Future<void> returnToSupplier({
    required int productId,
    required int quantity,
    int? supplierId,
    String? description,
    String? note,
  }) async {
    await _dio.post('/transactions/return', data: {
      'productId': productId,
      'quantity': quantity,
      if (supplierId != null) 'supplierId': supplierId,
      if (description != null) 'description': description,
      if (note != null) 'note': note,
    });
  }

  Future<void> updateStatus(int transactionId, String status) async {
    await _dio.put('/transactions/$transactionId', data: status);
  }
}