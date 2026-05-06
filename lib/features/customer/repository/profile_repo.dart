import 'dart:convert';
import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/constants/cache_helper.dart';
import 'package:shebin_shop/data/api.dart';
import 'package:shebin_shop/data/repository_model.dart';

class ProfileRepo {
  ProfileRepo._internal();

  static final ProfileRepo _singleton = ProfileRepo._internal();

  factory ProfileRepo() {
    return _singleton;
  }
  Future getProfileData() async {
    try {
      var userId = CacheHelper().getData(key: "userId");
      var response = await Api.get("/UserProfile?userId=$userId");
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

  Future aboutApp() async {
    try {
      var response = await Api.get("app-message");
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

  Future changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      var response = await Api.put(
        "/change-password",
        formData: json.encode({
          "userId": CacheHelper().getData(key: "userId"),
          "oldPassword": oldPassword,
          "newPassword": newPassword,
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

  Future updateUSerData({
    required String firstName,
    required String lastName,
    required String phoneNumber,
  }) async {
    try {
      var response = await Api.put(
        "/EditUserProfile",
        formData: json.encode({
          "userId": CacheHelper().getData(key: "userId"),
          "firstName": firstName,
          "lastName": lastName,
          "phoneNumber": phoneNumber,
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

  /// Upload profile photo using multipart form data
  /// API: PUT /AddProfilePhoto
  Future uploadProfilePhoto({required String imagePath}) async {
    try {
      var userId = CacheHelper().getData(key: "userId");
      String token = CacheHelper().getDataString(key: "TOKEN") ?? "";

      // Create multipart form data
      var formData = FormData.fromMap({
        'UserId': userId,
        'Photo': await MultipartFile.fromFile(
          imagePath,
          filename: imagePath.split('/').last,
        ),
      });

      var dio = Dio(
        BaseOptions(
          baseUrl: 'http://fenwbkam.runasp.net/',
          connectTimeout: 60000,
          receiveTimeout: 60000,
          sendTimeout: 60000,
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );

      var response = await dio.put(
        'AddProfilePhoto',
        data: formData,
      );

      log("Upload Profile Photo Status: ${response.statusCode}");
      log("Upload Profile Photo Response: ${response.data}");

      if (response.statusCode == SUCCESS_STATUS_CODE ||
          response.statusCode == SUCCESS_STATUS_CODE2) {
        return RepositoryModel(
            success: true,
            data: response.data['data'],
            message: response.data['message'] ?? "تم رفع الصورة بنجاح",
            statusCode: response.statusCode!);
      } else {
        return RepositoryModel(
            success: false,
            message: response.data['message'] ?? "فشل في رفع الصورة",
            statusCode: response.statusCode ?? SERVER_ERROR_CODE);
      }
    } on DioError catch (e) {
      log("DioError uploading profile photo: ${e.message}");
      log("Response: ${e.response?.data}");
      if (e.response != null) {
        return RepositoryModel(
            success: false,
            message: e.response?.data['message'] ?? "فشل في رفع الصورة",
            statusCode: e.response?.statusCode ?? SERVER_ERROR_CODE);
      }
      return RepositoryModel(
          success: false,
          message: "فشل في الاتصال بالخادم",
          statusCode: SERVER_ERROR_CODE);
    } catch (e) {
      log("Error uploading profile photo: $e");
      return RepositoryModel(
          success: false, message: e.toString(), statusCode: SERVER_ERROR_CODE);
    }
  }
}
