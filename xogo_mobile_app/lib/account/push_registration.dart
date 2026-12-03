import 'dart:async';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:xogo_mobile_app/api/api_client.dart';

/// Tells the API where to reach this install, so a Player's request reaches the
/// Caretaker's phone. Registers after sign-in and whenever FCM issues a new token.
class PushRegistration {
  PushRegistration._();

  static final PushRegistration instance = PushRegistration._();

  static const String _installationIdKey = 'push_installation_id';

  StreamSubscription<String>? _tokenRefresh;

  Future<void> start() async {
    await _register(await FirebaseMessaging.instance.getToken());
    await _tokenRefresh?.cancel();
    _tokenRefresh = FirebaseMessaging.instance.onTokenRefresh.listen(_register);
  }

  /// Call before signing out, while the request can still carry a token.
  Future<void> stop() async {
    await _tokenRefresh?.cancel();
    _tokenRefresh = null;
    try {
      await ApiClient.instance.delete(
        '/v1/caretaker/push-registration/${await _installationId()}',
      );
    } catch (e) {
      debugPrint('Could not remove the push registration: $e');
    }
  }

  Future<void> _register(String? fcmToken) async {
    if (fcmToken == null) {
      return;
    }
    try {
      await ApiClient.instance.put('/v1/caretaker/push-registration', {
        'installationId': await _installationId(),
        'fcmToken': fcmToken,
        'platform': Platform.isIOS ? 'ios' : 'android',
        // Only goes up, so an older request arriving late changes nothing.
        'sequence': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      debugPrint('Could not register for push notifications: $e');
    }
  }

  Future<String> _installationId() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String? id = prefs.getString(_installationIdKey);
    if (id == null) {
      id = const Uuid().v4();
      await prefs.setString(_installationIdKey, id);
    }
    return id;
  }
}
