import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final ValueNotifier<RemoteMessage?> foregroundMessage =
      ValueNotifier<RemoteMessage?>(null);

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  final ValueNotifier<String?> pendingRequest = ValueNotifier<String?>(null);

  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<RemoteMessage>? _messageSubscription;
  StreamSubscription<RemoteMessage>? _openedSubscription;

  String? _activeUid;
  String? _registeredToken;

  bool _initialized = false;

  static const String _vapidKey = String.fromEnvironment('FCM_VAPID_KEY');

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel',
    'DevSync Notifications',
    description: 'Collaboration request notifications',
    importance: Importance.high,
  );

  bool get _supported =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  Future<void> initialize() async {
    if (_initialized || !_supported) return;

    if (!kIsWeb) {
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      );

      await _local.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;

          if (payload == null) return;

          final parts = payload.split('|');

          if (parts.length == 2 &&
              parts.first == FirebaseAuth.instance.currentUser?.uid) {
            pendingRequest.value = parts.last;
          }
        },
      );

      await _local
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(_channel);

      final launchDetails = await _local.getNotificationAppLaunchDetails();

      final payload = launchDetails?.notificationResponse?.payload;

      if (launchDetails?.didNotificationLaunchApp == true && payload != null) {
        final parts = payload.split('|');

        if (parts.length == 2 &&
            parts.first == FirebaseAuth.instance.currentUser?.uid) {
          pendingRequest.value = parts.last;
        }
      }
    }

    _messageSubscription = FirebaseMessaging.onMessage.listen((message) {
      unawaited(_showForegroundNotification(message));
    });

    _openedSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
      _handleNotificationTap,
    );

    final initialMessage = await _messaging.getInitialMessage();

    if (initialMessage != null) {
      _handleNotificationTap(initialMessage);
    }

    _initialized = true;
  }

  Future<bool> registerDevice(String uid) async {
    if (!_supported) return false;

    await initialize();

    if (FirebaseAuth.instance.currentUser?.uid != uid) {
      return false;
    }

    final profile = await _firestore.collection('users').doc(uid).get();

    final preferences = profile.data()?['notificationPreferences'];

    if (preferences is Map && preferences['pushEnabled'] == false) {
      return false;
    }

    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus != AuthorizationStatus.authorized &&
        settings.authorizationStatus != AuthorizationStatus.provisional) {
      return false;
    }

    if (kIsWeb && _vapidKey.isEmpty) {
      debugPrint('FCM VAPID key is not configured.');
      return false;
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      final apnsToken = await _messaging.getAPNSToken();

      if (apnsToken == null) return false;
    }

    final token = await _messaging.getToken(
      vapidKey: kIsWeb ? _vapidKey : null,
    );

    if (token == null || FirebaseAuth.instance.currentUser?.uid != uid) {
      return false;
    }

    await _tokenSubscription?.cancel();

    _activeUid = uid;

    await _saveToken(uid, token);

    _tokenSubscription = _messaging.onTokenRefresh.listen((newToken) async {
      if (_activeUid != uid || FirebaseAuth.instance.currentUser?.uid != uid) {
        return;
      }

      try {
        await _saveToken(uid, newToken);
      } catch (_) {
        debugPrint('Unable to refresh notification token.');
      }
    });

    return true;
  }

  Future<void> _saveToken(String uid, String token) async {
    final devices = _firestore
        .collection('users')
        .doc(uid)
        .collection('devices');

    final previousToken = _registeredToken;

    final batch = _firestore.batch();

    if (previousToken != null && previousToken != token) {
      batch.delete(devices.doc(previousToken));
    }

    batch.set(devices.doc(token), {
      'token': token,
      'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();

    _registeredToken = token;
  }

  Future<void> unregisterDevice() async {
    foregroundMessage.value = null;
    if (!_supported) return;

    await _tokenSubscription?.cancel();
    _tokenSubscription = null;

    final uid = _activeUid ?? FirebaseAuth.instance.currentUser?.uid;

    _activeUid = null;

    String? token = _registeredToken;

    if (token == null) {
      try {
        token = await _messaging.getToken(vapidKey: kIsWeb ? _vapidKey : null);
      } catch (_) {}
    }

    if (uid != null && token != null) {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('devices')
          .doc(token)
          .delete();
    }

    await _messaging.deleteToken();

    _registeredToken = null;
    pendingRequest.value = null;
  }

  Future<bool> setPushEnabled(bool enabled) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) return false;

    await _firestore.collection('users').doc(uid).set({
      'notificationPreferences': {'pushEnabled': enabled},
    }, SetOptions(merge: true));

    if (enabled) {
      return registerDevice(uid);
    }

    await unregisterDevice();

    return true;
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null ||
        message.data['recipientId'] != uid ||
        _activeUid != uid) {
      return;
    }

    final notification = message.notification;

    if (notification == null) return;

    if (kIsWeb) {
      foregroundMessage.value = message;
      return;
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'high_importance_channel',
        'DevSync Notifications',
        channelDescription: 'Collaboration request notifications',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _local.show(
      id: message.messageId.hashCode & 0x7fffffff,
      title: notification.title,
      body: notification.body,
      notificationDetails: details,
      payload: '$uid|${message.data['requestId'] ?? ''}',
    );
  }

  void _handleNotificationTap(RemoteMessage message) {
    if (message.data['recipientId'] != FirebaseAuth.instance.currentUser?.uid) {
      return;
    }

    if (message.data['screen'] == 'requests') {
      pendingRequest.value = message.data['requestId']?.toString();
    }
  }

  Future<void> dispose() async {
    await _tokenSubscription?.cancel();
    await _messageSubscription?.cancel();
    await _openedSubscription?.cancel();

    _initialized = false;
  }
}
