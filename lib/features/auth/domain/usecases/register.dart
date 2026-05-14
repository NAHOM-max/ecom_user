import '../repositories/auth_repository.dart';
import '../../data/models/auth_response_model.dart';

class Register {
  final AuthRepository repository;

  Register(this.repository);

  Future<AuthResponseModel> call(String firstName, String lastName, String phoneNumber, String password) async {
    return await repository.register(firstName, lastName, phoneNumber, password);
  }
}