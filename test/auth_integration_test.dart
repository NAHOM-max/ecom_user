import 'package:flutter_test/flutter_test.dart';
import 'package:ecom_user/features/auth/data/models/auth_response_model.dart';
import 'package:ecom_user/features/auth/data/models/user_model.dart';

void main() {
  group('Auth Response Model Tests', () {
    test('should parse auth response correctly', () {
      // Arrange
      final json = {
        'accessToken': 'jwt-token',
        'refreshToken': 'refresh-token',
        'user': {
          'id': 'uuid',
          'firstName': 'John',
          'lastName': 'Doe',
          'phoneNumber': '+2519XXXXXXXX'
        }
      };

      // Act
      final authResponse = AuthResponseModel.fromJson(json);

      // Assert
      expect(authResponse.accessToken, 'jwt-token');
      expect(authResponse.refreshToken, 'refresh-token');
      expect(authResponse.user.id, 'uuid');
      expect(authResponse.user.firstName, 'John');
      expect(authResponse.user.lastName, 'Doe');
      expect(authResponse.user.phoneNumber, '+2519XXXXXXXX');
      expect(authResponse.user.fullName, 'John Doe');
    });

    test('should convert auth response to json correctly', () {
      // Arrange
      final user = UserModel(
        id: 'uuid',
        firstName: 'John',
        lastName: 'Doe',
        phoneNumber: '+2519XXXXXXXX',
      );
      final authResponse = AuthResponseModel(
        accessToken: 'jwt-token',
        refreshToken: 'refresh-token',
        user: user,
      );

      // Act
      final json = authResponse.toJson();

      // Assert
      expect(json['accessToken'], 'jwt-token');
      expect(json['refreshToken'], 'refresh-token');
      expect(json['user']['id'], 'uuid');
      expect(json['user']['firstName'], 'John');
      expect(json['user']['lastName'], 'Doe');
      expect(json['user']['phoneNumber'], '+2519XXXXXXXX');
    });
  });
}