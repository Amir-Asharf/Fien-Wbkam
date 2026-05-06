import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/data/api.dart';

import '../../../data/repository_model.dart';

class ProductRepo {
  ProductRepo._internal();

  static final ProductRepo _singleton = ProductRepo._internal();

  factory ProductRepo() {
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

  Future addProduct({
    required String productName,
    required String productDetails,
    required String productPrice,
    required int categoryId,
    required int shopId,
  }) async {
    try {
      var response = await Api.post("Api/V1/Product/Create",
          formData: json.encode({
            "name": productName,
            "description": productDetails,
            "price": productPrice,
            "categoryId": categoryId,
            "shopId": shopId,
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

  Future editProduct({
    required String productName,
    required String productDetails,
    required String productPrice,
    required int productId,
    required int shopId,
  }) async {
    try {
      var response = await Api.put("/Api/V1/Product/Edit",
          formData: json.encode({
            "name": productName,
            "description": productDetails,
            "price": productPrice,
            "productId": productId,
            "shopId": shopId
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

  Future addProductImage({
    required String imagePath,
    required int productId,
  }) async {
    try {
      var response = await Api.post(
        "Api/V1/ProductImage/Create",
        formData: FormData.fromMap({
          "ProductId": productId,
          "ImageUrl": await MultipartFile.fromFile(imagePath),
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

  Future updateProductImage({
    required String imagePath,
    required int imageId,
  }) async {
    try {
      var response = await Api.put(
        "/Api/V1/ProductImage/Edit",
        formData: FormData.fromMap({
          "Id": imageId,
          "ImageUrl": await MultipartFile.fromFile(imagePath),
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

  Future deleteProduct({
    required int productId,
  }) async {
    try {
      var response = await Api.delete("/Api/V1/Product/Delete/$productId");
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
