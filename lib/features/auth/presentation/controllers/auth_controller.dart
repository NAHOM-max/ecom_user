import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/login.dart';
import '../../domain/usecases/register.dart';
import '../../domain/usecases/logout.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../service/auth_bootstrap_service.dart';
import '../../../../core/exceptions/auth_exception.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

enum AuthStatus { guest, authenticated, loading }

class AuthState {
  final AuthStatus status;
  final User? user;
  final String? error;

  const AuthState({
    required this.status,
    this.user,
    this.error,
  });

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? error,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      error: error,
    );
  }
}

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSource();
});

final authRepositoryProvider = Provider<AuthRepositoryImpl>((ref) {
  return AuthRepositoryImpl(
    remoteDataSource: ref.watch(authRemoteDataSourceProvider),
  );
});

final loginUseCaseProvider = Provider<Login>((ref) {
  return Login(ref.watch(authRepositoryProvider));
});

final registerUseCaseProvider = Provider<Register>((ref) {
  return Register(ref.watch(authRepositoryProvider));
});

final logoutUseCaseProvider = Provider<Logout>((ref) {
  return Logout(ref.watch(authRepositoryProvider));
});

final authBootstrapServiceProvider = Provider<AuthBootstrapService>((ref) {
  return AuthBootstrapService(
    authDataSource: ref.watch(authRemoteDataSourceProvider),
  );
});

class AuthController extends StateNotifier<AuthState> {
  final Login _login;
  final Register _register;
  final Logout _logout;
  final AuthRepositoryImpl _repository;
  final AuthBootstrapService _bootstrapService;

  AuthController({
    required Login login,
    required Register register,
    required Logout logout,
    required AuthRepositoryImpl repository,
    required AuthBootstrapService bootstrapService,
  })  : _login = login,
        _register = register,
        _logout = logout,
        _repository = repository,
        _bootstrapService = bootstrapService,
        super(const AuthState(status: AuthStatus.loading)) {
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    try {
      // Web: Attempt silent authentication first
      if (kIsWeb) {
        final authResponse = await _bootstrapService.attemptSilentAuth();
        if (authResponse != null) {
          state = state.copyWith(
            status: AuthStatus.authenticated, 
            user: authResponse.user,
          );
          return;
        }
        // If silent auth fails, set to guest
        state = state.copyWith(status: AuthStatus.guest);
        return;
      }

      // Mobile: Check existing tokens
      final user = await _repository.getCurrentUser();
      final hasToken = await _repository.hasValidToken();
      
      if (user != null && hasToken) {
        state = state.copyWith(status: AuthStatus.authenticated, user: user);
      } else {
        await _repository.clearTokens();
        state = state.copyWith(status: AuthStatus.guest);
      }
    } catch (e) {
      await _repository.clearTokens();
      state = state.copyWith(status: AuthStatus.guest);
    }
  }

  Future<void> login(String phoneNumber, String password) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);
    try {
      final authResponse = await _login(phoneNumber, password);
      state = state.copyWith(status: AuthStatus.authenticated, user: authResponse.user);
    } on AuthException catch (e) {
      state = state.copyWith(
        status: AuthStatus.guest,
        error: e.message,
      );
    } on DioException catch (e) {
      String errorMessage = 'Login failed';
      if (e.response?.data != null && e.response!.data['message'] != null) {
        errorMessage = e.response!.data['message'];
      } else if (e.message != null) {
        errorMessage = e.message!;
      }
      state = state.copyWith(
        status: AuthStatus.guest,
        error: errorMessage,
      );
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.guest,
        error: 'An unexpected error occurred',
      );
    }
  }

  Future<void> register(String firstName, String lastName, String phoneNumber, String password) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);
    try {
      final authResponse = await _register(firstName, lastName, phoneNumber, password);
      state = state.copyWith(status: AuthStatus.authenticated, user: authResponse.user);
    } on AuthException catch (e) {
      state = state.copyWith(
        status: AuthStatus.guest,
        error: e.message,
      );
    } on DioException catch (e) {
      String errorMessage = 'Registration failed';
      if (e.response?.data != null && e.response!.data['message'] != null) {
        errorMessage = e.response!.data['message'];
      } else if (e.message != null) {
        errorMessage = e.message!;
      }
      state = state.copyWith(
        status: AuthStatus.guest,
        error: errorMessage,
      );
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.guest,
        error: 'An unexpected error occurred',
      );
    }
  }

  Future<void> logout() async {
    await _logout();
    state = const AuthState(status: AuthStatus.guest);
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(
    login: ref.watch(loginUseCaseProvider),
    register: ref.watch(registerUseCaseProvider),
    logout: ref.watch(logoutUseCaseProvider),
    repository: ref.watch(authRepositoryProvider),
    bootstrapService: ref.watch(authBootstrapServiceProvider),
  );
});