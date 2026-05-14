import 'package:flutter/foundation.dart';
import '../data/datasources/auth_remote_datasource.dart';
import '../data/models/auth_response_model.dart';

class AuthBootstrapService {
  final AuthRemoteDataSource _authDataSource;

  AuthBootstrapService({
    required AuthRemoteDataSource authDataSource,
  }) : _authDataSource = authDataSource;

  /// Attempts to restore authentication on web startup
  /// Returns AuthResponseModel if successful, null if failed
  Future<AuthResponseModel?> attemptSilentAuth() async {
    // Only run on web platform
    if (!kIsWeb) return null;

    try {
      return await _authDataSource.refreshToken();
    } catch (e) {
      // Silent failure - user will be treated as guest
      if (kDebugMode) {
        print('Silent auth failed: $e');
      }
      return null;
    }
  }
}