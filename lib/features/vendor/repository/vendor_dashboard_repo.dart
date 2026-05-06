import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/constants/cache_helper.dart';
import 'package:shebin_shop/data/api.dart';
import 'package:shebin_shop/features/vendor/models/category_model.dart';

import '../../../data/repository_model.dart';

class VendorDashboardRepo {
  VendorDashboardRepo._internal();

  static final VendorDashboardRepo _singleton = VendorDashboardRepo._internal();

  factory VendorDashboardRepo() {
    return _singleton;
  }
  Future getCategories() async {
    try {
      var response = await Api.get("Api/V1/Category/List");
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

  Future getVendorShops() async {
    try {
      var userId = CacheHelper().getData(key: "userId");
      var response = await Api.get("Api/V1/Shop/GetShopsByOwnerId/$userId");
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

  /// Get orders by shop ID with optional status filter
  /// Status values: 0 = Pending, 1 = Accepted, 2 = Rejected, 3 = Received
  Future getOrdersByShopId({required int shopId, int? orderStatus}) async {
    try {
      String endpoint = "Api/V1/Order/GetOrdersByShopId?shopId=$shopId";
      if (orderStatus != null) {
        endpoint += "&orderStatus=$orderStatus";
      }
      var response = await Api.get(endpoint);
      log(response.statusCode.toString());
      log(response.body.toString());
      if (response.statusCode == SUCCESS_STATUS_CODE) {
        return RepositoryModel(
            success: true,
            data: response.body ?? [],
            message: response.message,
            statusCode: response.statusCode!);
      } else {
        // Handle 404 (no orders) gracefully - not a real error
        return RepositoryModel(
            success: false,
            data: [],
            message: response.message ?? 'لا توجد طلبات',
            statusCode: response.statusCode ?? 404);
      }
    } catch (e) {
      log(e.toString());
      return RepositoryModel(
          success: false,
          data: [],
          message: e.toString(),
          statusCode: SERVER_ERROR_CODE);
    }
  }

  Future addShop({
    required String shopName,
    required String shopDetails,
    required String phoneNumber,
    required String whatsNumber,
    required String shopImage,
    required List<CategoryModel> categories,
  }) async {
    try {
      var response = await Api.post("Api/V1/Shop/Create",
          formData: FormData.fromMap({
            "Name": shopName,
            "Description": shopDetails,
            "PhoneNumber": phoneNumber,
            "WhatsappNumber": whatsNumber,
            "LogoUrl": await MultipartFile.fromFile(shopImage),
            "OwnerId": CacheHelper().getData(key: "userId"),
            "Categories": categories.map((e) => e.id).toList(),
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

  /// Change order status (Accept, Reject, etc.)
  /// Status values: 0 = Pending, 1 = Accepted, 2 = Rejected, 3 = Received
  Future changeOrderStatus(
      {required int orderId, required int orderStatus}) async {
    try {
      var response = await Api.put(
        "Api/V1/AdminDashboard/ChangeStatusOrder",
        formData: json.encode({
          "orderId": orderId,
          "orderStatus": orderStatus,
        }),
      );
      log(response.statusCode.toString());
      log(response.body.toString());
      if (response.statusCode == SUCCESS_STATUS_CODE) {
        return RepositoryModel(
            success: true,
            data: response.body,
            message: response.message ?? 'تم تغيير حالة الطلب بنجاح',
            statusCode: response.statusCode!);
      } else {
        return RepositoryModel(
            success: false,
            message: response.message ?? 'فشل في تغيير حالة الطلب',
            statusCode: response.statusCode ?? 400);
      }
    } catch (e) {
      log(e.toString());
      return RepositoryModel(
          success: false, message: e.toString(), statusCode: SERVER_ERROR_CODE);
    }
  }
}
