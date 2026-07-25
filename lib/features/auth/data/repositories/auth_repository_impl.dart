import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/network/providers.dart';
import '../../domain/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  final secureStorage = ref.watch(secureStorageProvider);
  return AuthRepositoryImpl(dioClient: dioClient, storage: secureStorage);
});

class AuthRepositoryImpl implements AuthRepository {
  final DioClient _dioClient;
  final FlutterSecureStorage _storage;

  AuthRepositoryImpl({required DioClient dioClient, required FlutterSecureStorage storage})
      : _dioClient = dioClient,
        _storage = storage;

  @override
  Future<void> login(String phone, String password) async {
    try {
      final response = await _dioClient.dio.post(
        '/auth/login',
        data: {
          'phone_number': phone,
          'password': password,
        },
      );

      final accessToken = response.data['access_token'];
      final refreshToken = response.data['refresh_token'];

      if (accessToken != null) {
        await _storage.write(key: 'access_token', value: accessToken);
        await _storage.write(key: 'refresh_token', value: refreshToken);
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['detail'] ?? 'Login failed');
    }
  }

  @override
  Future<void> register(String phone, String password, String fullName) async {
    try {
      await _dioClient.dio.post(
        '/auth/register',
        data: {
          'phone_number': phone,
          'password': password,
          'full_name': fullName,
          'role': 'SHOPKEEPER'
        },
      );
      
      // Auto login after registration
      await login(phone, password);
    } on DioException catch (e) {
      throw Exception(e.response?.data['detail'] ?? 'Registration failed');
    }
  }

  @override
  Future<void> logout() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
  }
}
