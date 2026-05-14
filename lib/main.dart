import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'core/network/api_client.dart';

void main() {
  // Initialize API client
  ApiClient().initialize();
  runApp(
    const ProviderScope(
      child: EcomApp(),
    ),
  );
}
