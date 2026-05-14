import 'package:flutter_test/flutter_test.dart';
import 'package:ecom_user/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:ecom_user/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:ecom_user/features/auth/domain/usecases/login.dart';
import 'package:ecom_user/features/auth/domain/usecases/register.dart';
import 'package:dio/dio.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';

@GenerateMocks([Dio])
import 'auth_e2e_test.mocks.dart';

void main() {
  group('Auth End-to-End Tests', () {
    late MockDio mockDio;
    late AuthRemoteDataSource dataSource;
    late AuthRepositoryImpl repository;
    late Login loginUseCase;
    late Register registerUseCase;

    setUp(() {
      mockDio = MockDio();
      dataSource = AuthRemoteDataSource();
      repository = AuthRepositoryImpl(remoteDataSource: dataSource);
      loginUseCase = Login(repository);
      registerUseCase = Register(repository);
    });

    test('complete login flow with new backend response', () async {
      // Arrange
      final responseJson = {
        'accessToken': 'jwt-token-123',
        'refreshToken': 'refresh-token-456',
        'user': {
          'id': 'user-uuid-789',
          'firstName': 'John',
          'lastName': 'Doe',
          'phoneNumber': '+2519XXXXXXXX'
        }
      };

      when(mockDio.post(
        any,
        data: anyNamed('data'),
      )).thenAnswer((_) async => Response(
        data: responseJson,
        statusCode: 200,
        requestOptions: RequestOptions(path: '/auth/login'),
      ));

      // Act
      final result = await loginUseCase('+2519XXXXXXXX', 'password123');

      // Assert
      expect(result.accessToken, 'jwt-token-123');
      expect(result.refreshToken, 'refresh-token-456');
      expect(result.user.id, 'user-uuid-789');
      expect(result.user.firstName, 'John');
      expect(result.user.lastName, 'Doe');
      expect(result.user.phoneNumber, '+2519XXXXXXXX');
      expect(result.user.fullName, 'John Doe');
    });

    test('complete registration flow with auto-login', () async {
      // Arrange
      final responseJson = {
        'accessToken': 'jwt-token-new-user',
        'refreshToken': 'refresh-token-new-user',
        'user': {
          'id': 'new-user-uuid',
          'firstName': 'Jane',
          'lastName': 'Smith',
          'phoneNumber': '+2519YYYYYYYY'
        }
      };

      when(mockDio.post(
        any,
        data: anyNamed('data'),
      )).thenAnswer((_) async => Response(
        data: responseJson,
        statusCode: 201,
        requestOptions: RequestOptions(path: '/auth/register'),
      ));

      // Act
      final result = await registerUseCase('Jane', 'Smith', '+2519YYYYYYYY', 'password123');

      // Assert - User should be automatically logged in after registration
      expect(result.accessToken, 'jwt-token-new-user');
      expect(result.refreshToken, 'refresh-token-new-user');
      expect(result.user.id, 'new-user-uuid');
      expect(result.user.firstName, 'Jane');
      expect(result.user.lastName, 'Smith');
      expect(result.user.phoneNumber, '+2519YYYYYYYY');
      expect(result.user.fullName, 'Jane Smith');
    });

    test('handles malformed response gracefully', () async {
      // Arrange
      when(mockDio.post(
        any,
        data: anyNamed('data'),
      )).thenAnswer((_) async => Response(
        data: 'invalid json',
        statusCode: 200,
        requestOptions: RequestOptions(path: '/auth/login'),
      ));

      // Act & Assert
      expect(
        () => loginUseCase('+2519XXXXXXXX', 'password123'),
        throwsException,
      );
    });

    test('handles empty response gracefully', () async {
      // Arrange
      when(mockDio.post(
        any,
        data: anyNamed('data'),
      )).thenAnswer((_) async => Response(
        data: '',
        statusCode: 200,
        requestOptions: RequestOptions(path: '/auth/login'),
      ));

      // Act & Assert
      expect(
        () => loginUseCase('+2519XXXXXXXX', 'password123'),
        throwsException,
      );
    });
  });
}