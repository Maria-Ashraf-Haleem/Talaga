import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

typedef AlertPayload = Map<String, String>;

class NotificationService {
  static final NotificationService instance = NotificationService._internal();
  NotificationService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();

  StreamSubscription<QuerySnapshot>? _salesSubscription;

  final StreamController<AlertPayload> _inAppAlertController =
  StreamController<AlertPayload>.broadcast();

  Stream<AlertPayload> get inAppAlertStream => _inAppAlertController.stream;

  Future<void> init() async {
    try {
      await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (!kIsWeb) {
        const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
        const iosSettings = DarwinInitializationSettings();
        const initSettings = InitializationSettings(
          android: androidSettings,
          iOS: iosSettings,
        );

        await _localNotifications.initialize(
          settings: initSettings,
        );
      }

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        if (message.notification != null) {
          showLocalNotification(
            title: message.notification!.title ?? 'Talaga Admin',
            body: message.notification!.body ?? '',
          );
        }
      });
    } catch (_) {}
  }

  Future<void> showLocalNotification({
    required String title,
    required String body,
  }) async {
    await SystemSound.play(SystemSoundType.alert);
    await HapticFeedback.mediumImpact();

    _inAppAlertController.add({'title': title, 'body': body});

    if (kIsWeb) return;

    const androidDetails = AndroidNotificationDetails(
      'talaga_admin_sales_channel',
      'Admin Sales & Stock Alerts',
      channelDescription: 'Notifications for new purchases and low stock',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(presentSound: true),
    );

    await _localNotifications.show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      notificationDetails: notificationDetails,
    );
  }

  void listenToSalesForAdmin() {
    if (_salesSubscription != null) return;

    final startTime = Timestamp.now();

    _salesSubscription = FirebaseFirestore.instance
        .collection('notifications')
        .where('createdAt', isGreaterThan: startTime)
        .snapshots()
        .listen((snapshot) {
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final data = change.doc.data();
          if (data == null) continue;

          showLocalNotification(
            title: data['title'] ?? 'New Sale!',
            body: data['body'] ?? 'A customer just purchased from the fridge.',
          );
        }
      }
    });
  }

  void stopListening() {
    _salesSubscription?.cancel();
    _salesSubscription = null;
  }
}