import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/auth_response_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;

  AuthRepositoryImpl({required AuthRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  @override
  Future<AuthResponseModel> login(String phoneNumber, String password) async {
    return await _remoteDataSource.login(phoneNumber, password);
  }

  @override
  Future<AuthResponseModel> register(String firstName, String lastName, String phoneNumber, String password) async {
    return await _remoteDataSource.register(firstName, lastName, phoneNumber, password);
  }

  @override
  Future<void> logout() async {
    await _remoteDataSource.logout();
  }

  @override
  Future<User?> getCurrentUser() async {
    return await _remoteDataSource.getCurrentUser();
  }

  @override
  Future<bool> hasValidToken() async {
    return await _remoteDataSource.hasValidToken();
  }

  @override
  Future<void> clearTokens() async {
    await _remoteDataSource.logout();
  }
}