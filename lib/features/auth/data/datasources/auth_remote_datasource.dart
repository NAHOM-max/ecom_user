import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../../core/exceptions/auth_exception.dart';
import '../models/user_model.dart';
import '../models/auth_response_model.dart';

class AuthRemoteDataSource {
  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  AuthRemoteDataSource({
    ApiClient? apiClient,
    TokenStorage? tokenStorage,
  })  : _apiClient = apiClient ?? ApiClient(),
        _tokenStorage = tokenStorage ?? TokenStorageImpl();

  Future<AuthResponseModel> login(String phoneNumber, String password) async {
    final response = await _apiClient.dio.post(
      '/auth/login',
      data: {
        'phoneNumber': phoneNumber,
        'password': password,
      },
    );

    if (response.statusCode == 200 && response.data != null) {
      final authResponse = AuthResponseModel.fromJson(response.data);
      await _handleAuthResponse(authResponse);
      return authResponse;
    } else {
      throw AuthException(
        'Login failed: ${response.data?['message'] ?? 'Unknown error'}',
        statusCode: response.statusCode,
      );
    }
  }

  Future<AuthResponseModel> register(
    String firstName,
    String lastName,
    String phoneNumber,
    String password,
  ) async {
    final response = await _apiClient.dio.post(
      '/auth/register',
      data: {
        'firstName': firstName,
        'lastName': lastName,
        'phoneNumber': phoneNumber,
        'password': password,
      },
    );

    if (response.statusCode == 201 && response.data != null) {
      final authResponse = AuthResponseModel.fromJson(response.data);
      await _handleAuthResponse(authResponse);
      return authResponse;
    } else {
      throw AuthException(
        'Registration failed: ${response.data?['message'] ?? 'Unknown error'}',
        statusCode: response.statusCode,
      );
    }
  }

  Future<void> logout() async {
    await _tokenStorage.clearTokens();
    await _clearUser();
  }

  Future<String?> getAccessToken() async {
    return await _tokenStorage.getAccessToken();
  }

  Future<UserModel?> getCurrentUser() async {
    if (kIsWeb) {
      return _webUser;
    } else {
      final storage = _secureStorage;
      final userData = storage != null ? await storage.read(key: 'user_data') : null;
      if (userData != null) {
        return UserModel.fromJson(json.decode(userData));
      }
    }
    return null;
  }

  Future<bool> hasValidToken() async {
    final token = await _tokenStorage.getAccessToken();
    return token != null;
  }

  Future<AuthResponseModel> refreshToken() async {
    final Map<String, dynamic> requestBody = {};
    
    if (!kIsWeb) {
      // Mobile: send refresh token in body
      final refreshToken = await _tokenStorage.getRefreshToken();
      if (refreshToken == null) {
        throw AuthException('No refresh token available', statusCode: 401);
      }
      requestBody['refreshToken'] = refreshToken;
    }
    // Web: refresh token is sent automatically via HttpOnly cookie
    print("started refresh >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>");
    final response = await _apiClient.dio.post(
      '/auth/refresh',
      data: requestBody,
    );
    print("started refresh >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>");
    print(response.data);
    if (response.statusCode == 200 && response.data != null) {
      final authResponse = AuthResponseModel.fromJson(response.data);
      await _handleAuthResponse(authResponse);
      return authResponse;
    } else {
      throw AuthException(
        'Token refresh failed: ${response.data?['message'] ?? 'Unknown error'}',
        statusCode: response.statusCode,
      );
    }
  }

  // Platform-specific user storage
  UserModel? _webUser;
  final FlutterSecureStorage? _secureStorage = kIsWeb ? null : const FlutterSecureStorage();

  Future<void> _saveUser(UserModel user) async {
    if (kIsWeb) {
      _webUser = user;
    } else {
      final storage = _secureStorage;
      if (storage != null) {
        await storage.write(key: 'user_data', value: json.encode(user.toJson()));
      }
    }
  }

  Future<void> _clearUser() async {
    if (kIsWeb) {
      _webUser = null;
    } else {
      final storage = _secureStorage;
      if (storage != null) {
        await storage.delete(key: 'user_data');
      }
    }
  }

  Future<void> _handleAuthResponse(AuthResponseModel authResponse) async {
    await _tokenStorage.saveAccessToken(authResponse.accessToken);
    if (!kIsWeb && authResponse.refreshToken != null) {
      await _tokenStorage.saveRefreshToken(authResponse.refreshToken!);
    }
    await _saveUser(authResponse.user);
  }
}
