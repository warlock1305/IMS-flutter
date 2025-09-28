import 'package:dio/dio.dart';
import '../../core/http_client.dart';
import '../common/models.dart';

class CategoriesRepository {
  final Dio _dio = ApiClient.I.dio;

  Future<List<CategoryDto>> getAll() async {
    final res = await _dio.get('/categories/all');
    final list = (res.data['categories'] as List<dynamic>? ?? []);
    return list.map((e) => CategoryDto.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<CategoryDto> getById(int id) async {
    final res = await _dio.get('/categories/$id');
    return CategoryDto.fromJson(res.data['category'] as Map<String, dynamic>);
  }

  Future<void> create({required String name}) async {
    await _dio.post('/categories/add', data: {'name': name});
  }

  Future<void> update({required int id, required String name}) async {
    await _dio.put('/categories/update/$id', data: {'name': name});
  }

  Future<void> delete(int id) async {
    await _dio.delete('/categories/delete/$id');
  }
}


