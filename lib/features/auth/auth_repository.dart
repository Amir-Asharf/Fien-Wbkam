import 'dart:convert';
import 'dart:developer';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shebin_shop/constants/api_endpoints.dart';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/data/api.dart';
import 'package:shebin_shop/data/repository_model.dart';

class AuthRepository {
  AuthRepository._internal();

  static final AuthRepository _singleton = AuthRepository._internal();

  factory AuthRepository() {
    return _singleton;
  }
  Future createAccount({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String role,
    required String phoneNumber,
  }) async {
    try {
      var response = await Api.post(
        "Api/V1/Authentication/SignUp",
        formData: json.encode({
          "firstName": firstName,
          "lastName": lastName,
          "email": email,
          "password": password,
          "phoneNumber": phoneNumber,
          "role": role,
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

  Future forgetPassword({
    required String email,
  }) async {
    try {
      var response = await Api.post(
        'SendOtpToEmail',
        formData: json.encode({"email": email}),
      );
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
      return RepositoryModel(
          success: false, message: e.toString(), statusCode: SERVER_ERROR_CODE);
    }
  }

  Future resendEmailOtp({
    required String email,
  }) async {
    try {
      var response = await Api.post(RESENDEMAILOTP,
          formData: json.encode({
            "email": email,
          }));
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
      return RepositoryModel(
          success: false, message: e.toString(), statusCode: SERVER_ERROR_CODE);
    }
  }

  Future verifyOtp({
    required String email,
    required String otp,
  }) async {
    try {
      var response = await Api.post("VerifyOtp",
          formData: json.encode({
            "email": email,
            "otp": otp,
          }));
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
      return RepositoryModel(
          success: false, message: e.toString(), statusCode: SERVER_ERROR_CODE);
    }
  }

  Future verifyEmailOtp({
    required String email,
    required String otp,
  }) async {
    try {
      var response = await Api.post('Users/verify-email-otp',
          formData: json.encode({
            "email": email,
            "otp": otp,
          }));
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
      return RepositoryModel(
          success: false, message: e.toString(), statusCode: SERVER_ERROR_CODE);
    }
  }

  Future changePAssword({
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      var response = await Api.post('ResetPassword',
          formData: json.encode({
            "email": email,
            "newPassword": password,
          }));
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
      return RepositoryModel(
          success: false, message: e.toString(), statusCode: SERVER_ERROR_CODE);
    }
  }

  Future login({
    required String email,
    required String password,
  }) async {
    try {
      final FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
      var response = await Api.post("Api/V1/Authentication/SginIn",
          formData: json.encode({
            "email": email,
            "password": password,
            // "Lang": lang,
            "fcmToken": await firebaseMessaging.getToken(),
          }));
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
      return RepositoryModel(
          success: false, message: e.toString(), statusCode: SERVER_ERROR_CODE);
    }
  }

  Future updateLanguage({
    required String lang,
  }) async {
    try {
      // var userId = await CacheHelper().getData(key: "id");
      var response = await Api.put("Account/update-lang",
          formData: json.encode({
            // "Id": userId,
            "Lang": lang,
          }));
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
      return RepositoryModel(
          success: false, message: e.toString(), statusCode: SERVER_ERROR_CODE);
    }
  }

  Future googleSignIn({
    required String idToken,
  }) async {
    try {
      var response = await Api.get(
        "Api/V1/Google/GoogleSignIn",
        queryParameters: {
          "IdToken": idToken,
        },
        removeToken: true,
      );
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
      return RepositoryModel(
          success: false, message: e.toString(), statusCode: SERVER_ERROR_CODE);
    }
  }
}
