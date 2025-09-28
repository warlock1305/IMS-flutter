import 'package:dio/dio.dart';
import '../../core/http_client.dart';

class AuthService {
  final Dio _dio = ApiClient.I.dio;

  Future<Map<String, dynamic>> login({required String email, required String password}) async {
    final res = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });

    final token = res.data['token'] as String?;
    final role = res.data['role'] as String?;
    
    if (token == null || token.isEmpty) {
      throw Exception('Invalid response: token missing');
    }
    
    await ApiClient.I.saveToken(token);
    
    return {
      'token': token,
      'role': role,
    };
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String phoneNumber,
  }) async {
    await _dio.post('/auth/register', data: {
      'name': name,
      'email': email,
      'password': password,
      'phoneNumber': phoneNumber,
    });
  }

  Future<void> logout() async {
    await ApiClient.I.clearToken();
  }
}


