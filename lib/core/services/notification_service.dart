import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._internal();
  NotificationService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();

  StreamSubscription<QuerySnapshot>? _purchaseSubscription;
  String? _activeHouseholdId;

  // Stream to show in-app banner & play sound on Web/Mobile when a notification arrives
  final StreamController<Map<String, String>> _inAppAlertController =
  StreamController<Map<String, String>>.broadcast();

  Stream<Map<String, String>> get inAppAlertStream =>
      _inAppAlertController.stream;

  /// 1. Initialize notifications on app startup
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
            title: message.notification!.title ?? 'Talaga',
            body: message.notification!.body ?? '',
          );
        }
      });
    } catch (_) {
      // Ignore platform-specific init errors on unsupported desktop/web environments
    }
  }

  /// 2. Display local push notification & play alert sound
  Future<void> showLocalNotification({
    required String title,
    required String body,
  }) async {
    // Play system alert sound & haptic feedback
    await SystemSound.play(SystemSoundType.alert);
    await HapticFeedback.mediumImpact();

    // Emit event for in-app popup banner (works on Web & Mobile)
    _inAppAlertController.add({'title': title, 'body': body});

    if (kIsWeb) return;

    const androidDetails = AndroidNotificationDetails(
      'talaga_household_channel',
      'Household Updates',
      channelDescription: 'Notifications when a family member buys an item',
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

  /// 3. Listen to household purchases in real-time and notify other members
  void listenToHouseholdPurchases({
    required String householdId,
    required String currentUserId,
  }) {
    if (_activeHouseholdId == householdId && _purchaseSubscription != null) {
      return;
    }

    _purchaseSubscription?.cancel();
    _activeHouseholdId = householdId;

    final startTime = Timestamp.now();

    _purchaseSubscription = FirebaseFirestore.instance
        .collection('notifications')
        .where('householdId', isEqualTo: householdId)
        .where('createdAt', isGreaterThan: startTime)
        .snapshots()
        .listen((snapshot) {
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final data = change.doc.data();
          if (data == null) continue;

          if (data['senderId'] != currentUserId) {
            showLocalNotification(
              title: data['title'] ?? 'Shopping List Updated',
              body: data['body'] ?? 'A household item was marked as bought.',
            );
          }
        }
      }
    });
  }

  /// 4. Stop listening when user signs out
  void stopListening() {
    _purchaseSubscription?.cancel();
    _purchaseSubscription = null;
    _activeHouseholdId = null;
  }
}