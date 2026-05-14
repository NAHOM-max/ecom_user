# E-Commerce User App - Authentication Implementation

## Overview
This Flutter app implements a complete JWT-based authentication system for an e-commerce platform with guest user support, secure token management, and automatic redirect logic.

## Architecture

### Clean Architecture Implementation
```
features/auth/
├── data/
│   ├── datasources/auth_remote_datasource.dart    # API calls & token storage
│   ├── models/user_model.dart                     # Data models
│   └── repositories/auth_repository_impl.dart     # Repository implementation
├── domain/
│   ├── entities/user.dart                         # Business entities
│   ├── repositories/auth_repository.dart          # Repository interface
│   └── usecases/                                  # Business logic
│       ├── login.dart
│       ├── register.dart
│       └── logout.dart
└── presentation/
    ├── controllers/auth_controller.dart           # State management
    ├── pages/                                     # UI screens
    │   ├── login_page.dart
    │   ├── signup_page.dart
    │   └── auth_gate.dart
    └── widgets/auth_form.dart                     # Reusable components
```

## Features Implemented

### ✅ User States
- **Guest**: Can browse products and use cart
- **Authenticated**: Full access to all features

### ✅ Authentication Screens
- **Login Page**: Phone number + password authentication
- **Sign Up Page**: Complete registration with auto-login
- **Auth Gate**: Automatic redirect logic for protected routes

### ✅ Security Features
- **JWT Token Management**: Access token + refresh token
- **Secure Storage**: 
  - Mobile: `flutter_secure_storage`
  - Web: In-memory storage (no persistence)
- **Automatic Token Refresh**: Transparent token renewal
- **Logout on Token Failure**: Automatic cleanup

### ✅ Protected Routes
Routes requiring authentication:
- `/checkout` - Order placement
- `/orders` - Order history
- `/transactions` - Transaction history

### ✅ Redirect Logic
- Guest users redirected to login when accessing protected routes
- After successful login, users return to original destination
- Authenticated users can't access login/signup pages

### ✅ State Management
- **Riverpod**: Clean dependency injection
- **StateNotifier**: Reactive state management
- **Loading States**: Proper UI feedback
- **Error Handling**: User-friendly error messages

## API Integration

### Endpoints
```dart
POST /auth/login      // Login with phone + password
POST /auth/register   // User registration
POST /auth/refresh    // Token refresh
```

### Request/Response Format
```json
// Login Request
{
  "phoneNumber": "+1234567890",
  "password": "password123"
}

// Login Response
{
  "accessToken": "jwt_access_token",
  "refreshToken": "jwt_refresh_token",
  "user": {
    "id": "user_id",
    "firstName": "John",
    "lastName": "Doe",
    "phoneNumber": "+1234567890"
  }
}
```

## Usage Examples

### Check Authentication Status
```dart
final authState = ref.watch(authControllerProvider);

if (authState.status == AuthStatus.authenticated) {
  // User is logged in
  print('Welcome ${authState.user!.fullName}');
} else {
  // User is guest
  print('Please login to continue');
}
```

### Login User
```dart
await ref.read(authControllerProvider.notifier).login(
  phoneNumber,
  password,
);
```

### Register User
```dart
await ref.read(authControllerProvider.notifier).register(
  firstName,
  lastName,
  phoneNumber,
  password,
);
```

### Logout User
```dart
await ref.read(authControllerProvider.notifier).logout();
```

### Protect Routes
```dart
GoRoute(
  path: '/protected',
  builder: (context, state) => AuthGate(
    currentPath: state.matchedLocation,
    child: const ProtectedScreen(),
  ),
),
```

## Security Considerations

### Token Storage
- **Mobile**: Tokens stored in secure keychain/keystore
- **Web**: Tokens stored in memory only (cleared on refresh)
- **Never logged**: Tokens never appear in console logs

### Token Refresh
- Automatic refresh on 401 responses
- Fallback to logout if refresh fails
- Retry mechanism for failed requests

### Input Validation
- Phone number format validation
- Password strength requirements
- XSS protection through proper encoding

## Testing

### Run Tests
```bash
flutter test test/auth_flow_test.dart
```

### Test Coverage
- Login/Signup form validation
- Authentication state management
- Protected route access
- Guest user experience

## Configuration

### Environment Setup
Update `lib/core/constants/app_constants.dart`:
```dart
static const String baseUrl = 'https://your-api-domain.com';
```

### Dependencies
```yaml
dependencies:
  flutter_riverpod: ^2.4.9
  go_router: ^12.1.3
  http: ^1.1.0
  flutter_secure_storage: ^9.0.0
```

## Production Checklist

### Security
- [ ] HTTPS endpoints configured
- [ ] Token expiration properly handled
- [ ] Secure storage implementation verified
- [ ] Input sanitization in place

### UX
- [ ] Loading states implemented
- [ ] Error messages user-friendly
- [ ] Offline handling considered
- [ ] Accessibility compliance

### Performance
- [ ] Token refresh optimized
- [ ] Memory leaks prevented
- [ ] Network timeouts configured

## Troubleshooting

### Common Issues

**Login fails with network error**
- Check API endpoint URL in `app_constants.dart`
- Verify network connectivity
- Check server CORS configuration

**Tokens not persisting on web**
- Expected behavior - web uses in-memory storage
- Users need to re-login after browser refresh

**Redirect loop on protected routes**
- Check AuthGate implementation
- Verify router configuration
- Ensure auth state is properly initialized

## Future Enhancements

### Planned Features
- [ ] Biometric authentication
- [ ] Social login (Google, Apple)
- [ ] Password reset functionality
- [ ] Email verification
- [ ] Multi-factor authentication

### Performance Optimizations
- [ ] Token caching strategy
- [ ] Background token refresh
- [ ] Offline authentication support