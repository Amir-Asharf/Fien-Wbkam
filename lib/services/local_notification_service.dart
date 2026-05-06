import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shebin_shop/features/chat/conversations_list_screen.dart';
import 'package:shebin_shop/features/notifications/notifications_screen.dart';
import 'package:shebin_shop/main.dart';

class LocalNotificationService {
  static FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static StreamController<NotificationResponse> streamController =
      StreamController();

  static onTap(NotificationResponse notificationResponse) {
    log("Notification tapped!");
    String? payload = notificationResponse.payload;
    streamController.add(notificationResponse);
    if (payload != null) {
      log("Payload: $payload");
      try {
        Map<String, dynamic> data = jsonDecode(payload);
        log("Parsed data: $data");
        String? status = data['status'];

        if (status == "new chat message") {
          navigatorKey.currentState?.push(
            MaterialPageRoute(
                builder: (context) => const ConversationsListScreen()),
          );
        } else if (status == "Notification") {
          navigatorKey.currentState?.push(
            MaterialPageRoute(
              builder: (context) => const NotificationsScreen(),
            ),
          );
        }
      } catch (e) {
        log("Error parsing payload: $e");
      }
    } else {
      log("Payload is null.");
    }
  }

  static Future init() async {
    // requesting permission for android 13 or higher
    flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    InitializationSettings settings = const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/launcher_icon'),
      iOS: DarwinInitializationSettings(),
    );

    await flutterLocalNotificationsPlugin.initialize(
      settings,
      onDidReceiveNotificationResponse: onTap,
      onDidReceiveBackgroundNotificationResponse: onTap,
    );
  }

  //basic Notification
  static void showBasicNotification(
      String? title, String? body, Map<String, dynamic> data) async {
    AndroidNotificationDetails android = const AndroidNotificationDetails(
      'id 1',
      'basic notification',
      importance: Importance.max,
      priority: Priority.high,
    );
    String payload = jsonEncode(data);
    NotificationDetails details = NotificationDetails(
      android: android,
    );
    await flutterLocalNotificationsPlugin.show(
      0,
      title,
      body,
      details,
      payload: payload,
    );
  }
}
