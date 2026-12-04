import 'package:flutter/foundation.dart';

/// Where the backend (`backend/`) is running.
///
/// Override for a real phone or a deployed server:
///   flutter run -t lib/main_prod.dart --dart-define=API_BASE_URL=http://192.168.1.20:3000/api
class ApiConfig {
  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    // The Android emulator reaches the host computer at 10.0.2.2, not localhost.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://localhost:3000/api';
  }

  // Generous because a free Render server can take ~30s to wake up.
  static const Duration timeout = Duration(seconds: 30);
}
