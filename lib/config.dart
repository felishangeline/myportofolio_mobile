import 'package:flutter/foundation.dart';

const String _envApiBaseUrl = String.fromEnvironment('API_BASE_URL');

/// Backend URL can be overridden with --dart-define=API_BASE_URL=...
String get apiBaseUrl {
  if (_envApiBaseUrl.isNotEmpty) return _envApiBaseUrl;
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8000';
  }
  return 'http://127.0.0.1:8000';
}
