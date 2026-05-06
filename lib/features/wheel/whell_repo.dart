import 'dart:convert';
import 'dart:developer';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/constants/cache_helper.dart';
import 'package:shebin_shop/data/api.dart';

import '../../../data/repository_model.dart';

class WheelRepo {
  WheelRepo._internal();

  static final WheelRepo _singleton = WheelRepo._internal();

  factory WheelRepo() {
    return _singleton;
  }
  Future spinWheel() async {
    try {
      var userID = CacheHelper().getData(key: "userId");
      var response = await Api.post("/Api/V1/Spin/SpinWheel",
          formData: json.encode({"userId": userID}));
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
