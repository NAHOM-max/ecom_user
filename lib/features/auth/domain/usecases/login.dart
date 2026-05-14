import '../repositories/auth_repository.dart';
import '../../data/models/auth_response_model.dart';

class Login {
  final AuthRepository repository;

  Login(this.repository);

  Future<AuthResponseModel> call(String phoneNumber, String password) async {
    return await repository.login(phoneNumber, password);
  }
}