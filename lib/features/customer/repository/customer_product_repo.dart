import 'dart:convert';
import 'dart:developer';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/constants/cache_helper.dart';
import 'package:shebin_shop/data/api.dart';

import '../../../data/repository_model.dart';

class CustomerProductRepo {
  CustomerProductRepo._internal();

  static final CustomerProductRepo _singleton = CustomerProductRepo._internal();

  factory CustomerProductRepo() {
    return _singleton;
  }
  Future getProductById({required int id}) async {
    try {
      var response = await Api.get("Api/V1/Product/$id");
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

  Future getAllProducts() async {
    try {
      var response = await Api.get("/Api/V1/Product/List");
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

  Future addToCart({
    required int productId,
    required int quantity,
    required String productName,
    required String productImage,
    required String categoryName,
    required num productPrice,
  }) async {
    try {
      var response = await Api.post(
        "api/Baskets/add-item?basketId=${CacheHelper().getData(key: "userId")}",
        formData: json.encode({
          "id": productId,
          "quantity": quantity,
          "name": productName,
          "imageUrl": productImage,
          "category": categoryName,
          "price": productPrice,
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
}
