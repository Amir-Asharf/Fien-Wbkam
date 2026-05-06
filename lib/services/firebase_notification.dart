// ignore_for_file: use_build_context_synchronously

import 'dart:developer';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/constants/cache_helper.dart';
import 'package:shebin_shop/features/chat/conversations_list_screen.dart';
import 'package:shebin_shop/features/notifications/notifications_provider.dart';
import 'package:shebin_shop/features/notifications/notifications_screen.dart';
import 'package:shebin_shop/main.dart';
import 'package:shebin_shop/services/local_notification_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Check if Firebase is already initialized to prevent duplicate app error
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyDGzejvYSwubdXupm30cwuQOnLNze_BULE",
        appId: "1:827240420568:android:3ee723ac7af1a4a6e373ad",
        messagingSenderId: "827240420568",
        projectId: "feinwbkam-1e708",
        storageBucket: "feinwbkam-1e708.firebasestorage.app",
      ),
    );
  }

  await LocalNotificationService.init();

  log('Handling a background message ${message.messageId}');
  // If the message contains a notification, the OS handles it.
  // If it's data-only, we might want to show it manually.
  // However, forcing a notification for all messages ensures visibility if OS fails or for consistency.
  // Especially if the backend sends data-only for Chat.
  if (message.notification == null) {
    LocalNotificationService.showBasicNotification(
      message.data['title'] ?? "رسالة جديدة",
      message.data['body'] ?? "لديك رسالة جديدة",
      message.data,
    );
  }
}

class FirebaseNotification {
  //! create instance from firebase messaging
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  //! initialize notification for app
  Future initializeNotification() async {
    await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    String? token = await _firebaseMessaging.getToken();
    log('fcm token: $token');
    await CacheHelper().init();
    CacheHelper().saveData(key: 'fcm_token', value: token);

    // Register background handler
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    await handleNotification();
  }

  handleMessage(RemoteMessage? message) {
    if (message == null) return;
    log('Message data: ${message.data}');
    log('Message title: ${message.notification?.title}');
    log('Message body: ${message.notification?.body}');
  }

  //! handle notification when recievded
  Future<void> handleNotification() async {
    // FOREGROUND
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (navigatorKey.currentState != null) {
        Provider.of<NotificationsProvider>(navigatorKey.currentState!.context,
                listen: false)
            .init();
      }

      log("notification foreground");
      log("${message.notification?.title}");
      log("=============${message.data}");

      LocalNotificationService.showBasicNotification(
        message.notification?.title ?? message.data['title'],
        message.notification?.body ?? message.data['body'],
        message.data,
      );
    });

    // OPENED APP from Background/Terminated (SYSTEM TRAY)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
      if (navigatorKey.currentContext != null) {
        await Provider.of<NotificationsProvider>(navigatorKey.currentContext!,
                listen: false)
            .getUnreadNotificationsCount();
      }
      final String? status = message.data['status'];
      if (status != null) {
        navigateBasedonStatus(status);
      }
    });

    // INITIAL MESSAGE (Terminated state)
    RemoteMessage? initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      log('Notification opened when app was terminated: ${initialMessage.data}');
      if (navigatorKey.currentContext != null) {
        await Provider.of<NotificationsProvider>(navigatorKey.currentContext!,
                listen: false)
            .getUnreadNotificationsCount();
      }

      if (initialMessage.data['status'] != null) {
        navigateBasedonStatus(initialMessage.data['status']);
      }
    }
  }

  void navigateBasedonStatus(String status) {
    log("Navigating based on status: $status");
    if (status == "new chat message") {
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (context) => const ConversationsListScreen(),
        ),
      );
    } else if (status == "Notification") {
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (context) => const NotificationsScreen(),
        ),
      );
    }
  }
}
