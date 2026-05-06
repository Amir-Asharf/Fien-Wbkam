import 'dart:convert';
import 'dart:developer';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/data/api.dart';
import 'package:shebin_shop/data/repository_model.dart';

class AdminOrdersRepo {
  AdminOrdersRepo._internal();

  static final AdminOrdersRepo _singleton = AdminOrdersRepo._internal();

  factory AdminOrdersRepo() {
    return _singleton;
  }
  Future getOrders() async {
    try {
      var response = await Api.get(
          "Api/V1/AdminDashboard/GetOrders-GroupedWithStatusAdmin");
      log(response.statusCode.toString());
      log(response.body.toString());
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
      log(e.toString());
      return RepositoryModel(
          success: false, message: e.toString(), statusCode: SERVER_ERROR_CODE);
    }
  }

  Future acceptOrder({
    required int orderID,
  }) async {
    try {
      log("orderID");
      var response = await Api.put("Api/V1/AdminDashboard/ChangeStatusOrder",
          formData: json.encode(
            {"orderId": orderID, "orderStatus": 1}
          ));
      log(response.statusCode.toString());
      log(response.body.toString());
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
      log(e.toString());
      return RepositoryModel(
          success: false, message: e.toString(), statusCode: SERVER_ERROR_CODE);
    }
  }
   Future rejectOrder({
    required int orderID,
  }) async {
    try {
      var response = await Api.put("Api/V1/AdminDashboard/ChangeStatusOrder",
          formData: json.encode(
            {"orderId": orderID, "orderStatus": 2
          }));
      log(response.statusCode.toString());
      log(response.body.toString());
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
      log(e.toString());
      return RepositoryModel(
          success: false, message: e.toString(), statusCode: SERVER_ERROR_CODE);
    }
  }
    Future recieveOrder({
    required int orderID,
  }) async {
    try {
      var response = await Api.put("Api/V1/AdminDashboard/ChangeStatusOrder",
          formData: json.encode(
            {"orderId": orderID, "orderStatus": 3
          }));
      log(response.statusCode.toString());
      log(response.body.toString());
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
      log(e.toString());
      return RepositoryModel(
          success: false, message: e.toString(), statusCode: SERVER_ERROR_CODE);
    }
  }

  Future getOrderById(int orderID) async {
    try {
      var response = await Api.get("Api/V1/Order/$orderID");
      log(response.statusCode.toString());
      log(response.body.toString());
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
      log(e.toString());
      return RepositoryModel(
          success: false, message: e.toString(), statusCode: SERVER_ERROR_CODE);
    }
  }
}
