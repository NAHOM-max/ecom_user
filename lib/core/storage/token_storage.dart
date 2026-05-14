import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class TokenStorage {
  Future<String?> getAccessToken();
  Future<void> saveAccessToken(String token);
  Future<String?> getRefreshToken();
  Future<void> saveRefreshToken(String token);
  Future<void> clearTokens();
}

class TokenStorageImpl implements TokenStorage {
  static final TokenStorageImpl _instance = TokenStorageImpl._internal();
  factory TokenStorageImpl() => _instance;
  TokenStorageImpl._internal();

  final FlutterSecureStorage? _secureStorage = kIsWeb ? null : const FlutterSecureStorage();
  
  // In-memory storage for web
  String? _webAccessToken;

  @override
  Future<String?> getAccessToken() async {
    if (kIsWeb) {
      return _webAccessToken;
    } else {
      return await _secureStorage?.read(key: 'access_token');
    }
  }

  @override
  Future<void> saveAccessToken(String token) async {
    if (kIsWeb) {
      _webAccessToken = token;
    } else {
      await _secureStorage?.write(key: 'access_token', value: token);
    }
  }

  @override
  Future<String?> getRefreshToken() async {
    if (kIsWeb) {
      return null;
    } else {
      return await _secureStorage?.read(key: 'refresh_token');
    }
  }

  @override
  Future<void> saveRefreshToken(String token) async {
    if (kIsWeb) {
      return;
    } else {
      await _secureStorage?.write(key: 'refresh_token', value: token);
    }
  }

  @override
  Future<void> clearTokens() async {
    if (kIsWeb) {
      _webAccessToken = null;
    } else {
      await _secureStorage?.delete(key: 'access_token');
      await _secureStorage?.delete(key: 'refresh_token');
    }
  }
}