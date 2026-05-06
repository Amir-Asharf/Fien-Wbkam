

import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/data/api.dart';
import 'package:shebin_shop/data/repository_model.dart';

class NotificationRepo {
  NotificationRepo._internal();

  static final NotificationRepo _singleton = NotificationRepo._internal();

  factory NotificationRepo() {
    return _singleton;
  }
  Future getAllNotitifications() async {
    try {
      var response = await Api.get("/Api/V1/Notification/GetNotificationsForUser");
      if (response.statusCode == SUCCESS_STATUS_CODE) {
        return RepositoryModel(
            success: true,
            data: response.body,
            message: response.message,
            statusCode: response.statusCode!);
      } else {
        return RepositoryModel(
            success: false,
            message: response.message,
            statusCode: response.statusCode!);
      }
    } catch (e) {
      return RepositoryModel(
          success: false, message: e.toString(), statusCode: SERVER_ERROR_CODE);
    }
  }

  Future getNumOfNotification() async {
    try {
      var response =
          await Api.get("/Api/V1/Dashboard/GetDashboardData");
      if (response.statusCode == SUCCESS_STATUS_CODE) {
        return RepositoryModel(
            success: true,
            data: response.body,
            message: response.message,
            statusCode: response.statusCode!);
      } else {
        return RepositoryModel(
            success: false,
            message: response.message,
            statusCode: response.statusCode!);
      }
    } catch (e) {
      return RepositoryModel(
          success: false, message: e.toString(), statusCode: SERVER_ERROR_CODE);
    }
  }

  Future markAsRead({
    required int notificationId,
  }) async {
    try {
      var response = await Api.post(
          "/Api/V1/Notification/MarkAsRead/$notificationId");
      if (response.statusCode == SUCCESS_STATUS_CODE) {
        return RepositoryModel(
            success: true,
            data: response.body,
            message: response.message,
            statusCode: response.statusCode!);
      } else {
        return RepositoryModel(
            success: false,
            message: response.message,
            statusCode: response.statusCode!);
      }
    } catch (e) {
      return RepositoryModel(
          success: false, message: e.toString(), statusCode: SERVER_ERROR_CODE);
    }
  }
   Future deleteNotification({
    required int notificationId,
  }) async {
    try {
      var response = await Api.delete(
          "/Api/V1/Notification/DeleteNotification/$notificationId");
      if (response.statusCode == SUCCESS_STATUS_CODE) {
        return RepositoryModel(
            success: true,
            data: response.body,
            message: response.message,
            statusCode: response.statusCode!);
      } else {
        return RepositoryModel(
            success: false,
            message: response.message,
            statusCode: response.statusCode!);
      }
    } catch (e) {
      return RepositoryModel(
          success: false, message: e.toString(), statusCode: SERVER_ERROR_CODE);
    }
  }
}
