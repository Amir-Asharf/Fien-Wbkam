import 'dart:convert';
import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/data/api.dart';
import 'package:shebin_shop/data/repository_model.dart';

class AdminOffersRepo {
  AdminOffersRepo._internal();

  static final AdminOffersRepo _singleton = AdminOffersRepo._internal();

  factory AdminOffersRepo() {
    return _singleton;
  }
  Future getShopsWithProducts() async {
    try {
      var response = await Api.get("Api/V1/Shop/GetShopsWithProducts");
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

  Future getOffers() async {
    try {
      var response = await Api.get("Api/V1/ProductOffer/List");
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
  Future getOffersByCatId(int catID) async {
    try {
      var response = await Api.get("Api/V1/ProductOffer/GetProductOfferByCategoryId/$catID");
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

  Future addOffer({
    required int productId,
    required String description,
    required String imageurl,
    required String discountPercentage,
    required String totalPrice,
    required String startDate,
    required String endDate,
  }) async {
    try {
      var response = await Api.post("/Api/V1/ProductOffer/Create",
          formData: FormData.fromMap({
            'Description': description,
            'DiscountAmount': double.parse(totalPrice),
            'DiscountPercentage': double.parse(discountPercentage),
            'StartDate': startDate,
            'EndDate': endDate,
            'ProductId': productId,
            'ImageUrl': await MultipartFile.fromFile(imageurl),
            "IsActive": true,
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

  Future deleteOffer({
    required int offerId
  }) async {
    try {
      var response = await Api.delete("/Api/V1/ProductOffer/Delete/$offerId");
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
          formData: json.encode({"orderId": orderID, "orderStatus": 3}));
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
