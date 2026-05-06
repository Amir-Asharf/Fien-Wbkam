import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:shebin_shop/core/methods/status_request.dart';
import 'package:shebin_shop/data/repository_model.dart';
import 'package:shebin_shop/features/notifications/notification_model.dart';
import 'package:shebin_shop/features/notifications/notification_repo.dart';

class NotificationsProvider extends ChangeNotifier {
  List<NotificationModel> notifications = [];
  StatusRequest statusRequest = StatusRequest.initial;
  int unreadNotificationsCount = 0;
  int unreadMessagesCount = 0;
  int basketCount = 0;

  updateNotificationCount(){
    unreadNotificationsCount  = unreadNotificationsCount - 1;
    log(unreadNotificationsCount.toString());
    notifyListeners();
  }


  getAllNotifications() async {
    notifications.clear();
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel =
        await NotificationRepo().getAllNotitifications();
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
      notifyListeners();
      for (var element in repositoryModel.data) {
        notifications.add(NotificationModel.fromJson(element));
      }
      // await getUnreadNotificationsCount();
    } else {
      statusRequest = StatusRequest.failure;
      notifications.clear();
      notifyListeners();
    }
  }

  getUnreadNotificationsCount() async {
    RepositoryModel repositoryModel =
        await NotificationRepo().getNumOfNotification();
    if (repositoryModel.success) {
      unreadNotificationsCount = repositoryModel.data['totalUnreadNotifications'];
      // unreadMessagesCount = repositoryModel.data['unreadChatsCount'];
      basketCount = repositoryModel.data['totalItemInBasket'];
      notifyListeners();
    }
  }

  init() async {
    await Future.wait<void>([
      getUnreadNotificationsCount(),
      getAllNotifications(),
    ]);
  }

  markAsRead({required NotificationModel notification }) async {
    unreadNotificationsCount = unreadNotificationsCount - 1;
    notification.isRead = true;
    notifyListeners();
    await NotificationRepo().markAsRead(notificationId: notification.id!);
    await getUnreadNotificationsCount();
    

  }
  deleteNotification({required NotificationModel notification }) async {
    notifications.remove(notification);
    notifyListeners();
    await NotificationRepo().deleteNotification(notificationId: notification.id!);
    await getUnreadNotificationsCount();
    

  }
}
