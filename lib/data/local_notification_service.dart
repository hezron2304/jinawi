import 'package:flutter/services.dart';

/// Lightweight native Android system notification bridge.
/// Uses a zero-dependency MethodChannel to Android's NotificationManager
/// (high-priority heads-up alerts) and safely no-ops in unit tests / web.
class LocalNotificationService {
  LocalNotificationService._();

  static const MethodChannel _channel =
      MethodChannel('com.aistudio.jinawipasok.jinawi/notifications');

  static int _nextId = 100;

  static Future<void> initialize() async {
    try {
      await _channel.invokeMethod<void>('requestPermission');
    } catch (_) {
      // Non-Android platform or unit test environment — ignore safely.
    }
  }

  static Future<void> showAgentAlert({
    required String title,
    required String body,
  }) async {
    try {
      _nextId = (_nextId + 1) % 90000 + 100;
      await _channel.invokeMethod<void>('showNotification', <String, dynamic>{
        'id': _nextId,
        'title': title,
        'body': body,
      });
    } catch (_) {
      // Non-Android platform or unit test environment — ignore safely.
    }
  }
}

