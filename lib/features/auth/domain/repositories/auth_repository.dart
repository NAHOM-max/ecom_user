import '../entities/user.dart';
import '../../data/models/auth_response_model.dart';

abstract class AuthRepository {
  Future<AuthResponseModel> login(String phoneNumber, String password);
  Future<AuthResponseModel> register(String firstName, String lastName, String phoneNumber, String password);
  Future<void> logout();
  Future<User?> getCurrentUser();
  Future<bool> hasValidToken();
  Future<void> clearTokens();
}