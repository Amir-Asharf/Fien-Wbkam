import 'dart:convert';
import 'dart:developer';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/data/api.dart';

import '../../../data/repository_model.dart';

class AdminShopsRepo {
  AdminShopsRepo._internal();

  static final AdminShopsRepo _singleton = AdminShopsRepo._internal();

  factory AdminShopsRepo() {
    return _singleton;
  }

  Future getAllShops() async {
    try {
      var response =
          await Api.get("Api/V1/AdminDashboard/GetShopsWithAllStatus");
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

  Future acceptShop({
    required int shopId,
  }) async {
    try {
      var response = await Api.post("/Api/V1/AdminDashboard/AcceptOrRejectShop",
          formData: json.encode({"shopId": shopId, "status": 1}));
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
  Future rejectShop({
    required int shopId,
  }) async {
    try {
      var response = await Api.post("/Api/V1/AdminDashboard/AcceptOrRejectShop",
          formData: json.encode({"shopId": shopId, "status": 2}));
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
