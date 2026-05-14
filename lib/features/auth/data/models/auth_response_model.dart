import 'package:flutter/foundation.dart';
import 'user_model.dart';

class AuthResponseModel {
  final String accessToken;
  final String? refreshToken;
  final UserModel user;

  AuthResponseModel({
    required this.accessToken,
    this.refreshToken,
    required this.user,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      accessToken: json['accessToken'],
      refreshToken: kIsWeb ? null : json['refreshToken'],
      user: UserModel.fromJson(json['user']),
    );
  }

  Map<String, dynamic> toJson() {
    final map = {
      'accessToken': accessToken,
      'user': user.toJson(),
    };
    if (!kIsWeb && refreshToken != null) {
      map['refreshToken'] = refreshToken!;
    }
    return map;
  }
}