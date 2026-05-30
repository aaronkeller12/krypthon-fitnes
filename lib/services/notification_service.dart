import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Top-level handler required by FCM for background messages
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await NotificationService.instance._showLocal(message);
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _fcm = FirebaseMessaging.instance;
  final _local = FlutterLocalNotificationsPlugin();

  static const _channel = AndroidNotificationChannel(
    'krypthon_high',
    'KRYPTHON FITNESS',
    description: 'Notificaciones de la app Krypthon',
    importance: Importance.high,
  );

  Future<void> init() async {
    // Request permission
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Init local notifications
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _local.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );

    // Create Android channel
    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    // Foreground messages
    FirebaseMessaging.onMessage.listen((msg) => _showLocal(msg));

    // Background handler (set in main.dart)
  }

  Future<void> _showLocal(RemoteMessage msg) async {
    final notification = msg.notification;
    if (notification == null) return;
    await _local.show(
      notification.hashCode,
      notification.title ?? 'KRYPTHON FITNESS',
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  /// Save FCM token to Firestore so admin can send targeted pushes
  Future<void> saveTokenForUser(String uid) async {
    final token = await _fcm.getToken();
    if (token == null) return;
    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'fcmToken': token,
      'tokenUpdatedAt': DateTime.now().toIso8601String(),
    });
    // Refresh on token rotation
    _fcm.onTokenRefresh.listen((newToken) {
      FirebaseFirestore.instance.collection('users').doc(uid).update({
        'fcmToken': newToken,
        'tokenUpdatedAt': DateTime.now().toIso8601String(),
      });
    });
  }

  /// Send notification to a specific user via Firestore trigger
  /// (A Cloud Function watches `notifications` collection and calls FCM Admin SDK)
  Future<void> sendNotification({
    required String toUid,
    required String title,
    required String body,
    Map<String, String>? data,
  }) async {
    await FirebaseFirestore.instance.collection('notifications').add({
      'toUid': toUid,
      'title': title,
      'body': body,
      'data': data ?? {},
      'sentAt': DateTime.now().toIso8601String(),
      'delivered': false,
    });
  }
}
