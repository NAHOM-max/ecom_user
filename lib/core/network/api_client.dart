import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';
import '../storage/token_storage.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  late final Dio _dio;
  final TokenStorage _tokenStorage = TokenStorageImpl();
  bool _isRefreshing = false;
  final List<RequestOptions> _pendingRequests = [];

  Dio get dio => _dio;

  void initialize() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: AppConstants.apiTimeout,
      receiveTimeout: AppConstants.apiTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      extra: {
        'withCredentials': true,
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: _onRequest,
      onError: _onError,
    ));
  }

  Future<void> _onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Skip auth for login/register/refresh endpoints
    if (_isAuthEndpoint(options.path)) {
      return handler.next(options);
    }

    final token = await _tokenStorage.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  Future<void> _onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401 && !_isAuthEndpoint(err.requestOptions.path)) {
      if (_isRefreshing) {
        // Queue the request to retry after refresh completes
        _pendingRequests.add(err.requestOptions);
        return;
      }

      _isRefreshing = true;
      
      try {
        final newToken = await _refreshToken();
        if (newToken != null) {
          // Retry original request with new token
          final requestOptions = err.requestOptions;
          requestOptions.headers['Authorization'] = 'Bearer $newToken';
          
          final response = await _dio.fetch(requestOptions);
          
          // Process any pending requests
          await _processPendingRequests(newToken);
          
          return handler.resolve(response);
        } else {
          // Refresh failed, clear tokens and let auth controller handle logout
          await _tokenStorage.clearTokens();
          await _processPendingRequests(null);
        }
      } catch (e) {
        await _tokenStorage.clearTokens();
        await _processPendingRequests(null);
      } finally {
        _isRefreshing = false;
      }
    }
    
    handler.next(err);
  }

  Future<String?> _refreshToken() async {
    try {
      final Map<String, dynamic> requestBody = {};
      
      if (!kIsWeb) {
        // Mobile: send refresh token in body
        final refreshToken = await _tokenStorage.getRefreshToken();
        if (refreshToken == null) return null;
        requestBody['refreshToken'] = refreshToken;
      }
      // Web: refresh token is sent automatically via HttpOnly cookie

      final response = await _dio.post(
        '/auth/refresh',
        data: requestBody,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final newAccessToken = response.data['accessToken'];
        if (newAccessToken != null) {
          await _tokenStorage.saveAccessToken(newAccessToken);
          return newAccessToken;
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Token refresh failed: $e');
      }
    }
    
    return null;
  }

  Future<void> _processPendingRequests(String? newToken) async {
    final requests = List<RequestOptions>.from(_pendingRequests);
    _pendingRequests.clear();

    for (final request in requests) {
      if (newToken != null) {
        request.headers['Authorization'] = 'Bearer $newToken';
        try {
          await _dio.fetch(request);
        } catch (e) {
          // Individual request failed, but we don't need to handle it here
        }
      }
    }
  }

  bool _isAuthEndpoint(String path) {
    return path.contains('/auth/login') || 
           path.contains('/auth/register') || 
           path.contains('/auth/refresh');
  }
}

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient();
  client.initialize();
  return client;
});