import 'package:dio/dio.dart';
import '../../core/http_client.dart';
import '../common/models.dart';

class SuppliersRepository {
  final Dio _dio = ApiClient.I.dio;

  Future<List<SupplierDto>> getAll() async {
    final res = await _dio.get('/suppliers/all');
    final list = (res.data['suppliers'] as List<dynamic>? ?? []);
    return list.map((e) => SupplierDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<SupplierDto> getById(int id) async {
    final res = await _dio.get('/suppliers/$id');
    return SupplierDto.fromJson(res.data['supplier'] as Map<String, dynamic>);
  }

  Future<void> create({
    required String name,
    required String contactInfo,
    String? address,
  }) async {
    await _dio.post('/suppliers/add', data: {
      'name': name,
      'contactInfo': contactInfo,
      if (address != null) 'address': address,
    });
  }

  Future<void> update({
    required int id,
    String? name,
    String? contactInfo,
    String? address,
  }) async {
    await _dio.put('/suppliers/update/$id', data: {
      if (name != null) 'name': name,
      if (contactInfo != null) 'contactInfo': contactInfo,
      if (address != null) 'address': address,
    });
  }

  Future<void> delete(int id) async {
    await _dio.delete('/suppliers/delete/$id');
  }
}


