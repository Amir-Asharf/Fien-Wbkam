import 'dart:developer';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/constants/cache_helper.dart';
import 'package:shebin_shop/data/api.dart';
import 'package:shebin_shop/data/repository_model.dart';

class CartRepo {
  CartRepo._internal();

  static final CartRepo _singleton = CartRepo._internal();

  factory CartRepo() {
    return _singleton;
  }
  Future getBasket() async {
    try {
      var response = await Api.get(
          "/api/Baskets/get-basket/${CacheHelper().getData(key: "userId")}");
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

  Future editCartItem({
    required String basketId,
    required int itemId,
    required int newQuantity,
  }) async {
    try {
      var response = await Api.put(
        "/api/Baskets/update-item-quantity",
        queryParameters: {
          "basketId": CacheHelper().getData(key: "userId"),
          "itemId": itemId,
          "newQuantity": newQuantity,
        },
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

  Future removeCartItem({
    required String basketId,
    required int itemId,
  }) async {
    try {
      var response =
          await Api.delete("/api/Baskets/remove-item/$basketId/$itemId");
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
