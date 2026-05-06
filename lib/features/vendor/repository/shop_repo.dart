import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/constants/cache_helper.dart';
import 'package:shebin_shop/data/api.dart';

import '../../../data/repository_model.dart';

class ShopRepo {
  ShopRepo._internal();

  static final ShopRepo _singleton = ShopRepo._internal();

  factory ShopRepo() {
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
  Future getShopById(int shopId) async {
    try {
      var response = await Api.get("/Api/V1/Shop/$shopId");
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

  Future addShop({
    required String shopName,
    required String shopDetails,
    required String phoneNumber,
    required String whatsNumber,
    required String shopImage,
    required String facebookLink,
    required int mainCategoryId,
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
            "MainCategoryId": mainCategoryId,
            "FacebookUrl":facebookLink,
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

  Future editShop({
    required String shopName,
    required String shopDetails,
    required String phoneNumber,
    required String whatsNumber,
    String? shopImage,
    required int shopId,
    required String facebookLink,
  }) async {
    try {
      var response = await Api.put(
        "/Api/V1/Shop/Edit",
        formData: FormData.fromMap({
          "shopId": shopId,
          "Name": shopName,
          "Description": shopDetails,
          "PhoneNumber": phoneNumber,
          "WhatsappNumber": whatsNumber,
          "LogoUrl": shopImage == null
              ? null
              : await MultipartFile.fromFile(shopImage),
          "OwnerId": CacheHelper().getData(key: "userId"),
          "FacebookUrl":facebookLink,
        }),
      );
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

  Future deleteShop({
    required int shopId,
  }) async {
    try {
      var response = await Api.delete("/Api/V1/Shop/Delete/$shopId");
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
