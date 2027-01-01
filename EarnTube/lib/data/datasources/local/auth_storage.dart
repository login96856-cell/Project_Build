// Auth storage implementation; existing project logic preserved.
import 'package:flutter/services.dart';

class AuthStorage {
  static const MethodChannel _channel = MethodChannel('earntube/auth_storage');

  static Future<String?> readToken() =>
      _channel.invokeMethod<String>('readToken');

  static Future<void> writeToken(String token) =>
      _channel.invokeMethod<void>('writeToken', {'token': token});

  static Future<void> clearToken() =>
      _channel.invokeMethod<void>('clearToken');
}
