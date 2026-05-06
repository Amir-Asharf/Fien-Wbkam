// ignore_for_file: avoid_print, no_leading_underscores_for_local_identifiers, prefer_conditional_assignment
import 'dart:async';
import 'dart:io';

import 'package:dio/adapter.dart';
import 'package:dio/dio.dart';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/constants/cache_helper.dart';
import 'package:shebin_shop/data/api_response.dart';
import '../constants/app_config.dart';

class Api {
  static Future<ApiResponse> delete(String resource,
      {dynamic formData,
      Map<String, dynamic>? headers,
      int? branchID,
      Map<String, dynamic>? queryParameters,
      int timeout = 60000,
      bool removeDeviceId = false,
      bool removeToken = false}) async {
    if (headers == null) headers = {};
    headers[ACCEPT] = APPLICATION_JSON;
    String token = CacheHelper().getDataString(key: "TOKEN") ?? "";
    if (!removeToken) {
      headers[AUTHORIZATION] = 'Bearer $token';
    }
    if (CacheHelper().getDataString(key: "lang") == null) {
      headers[LANG] = "en-US";
    } else if (CacheHelper().getDataString(key: "lang") == "en") {
      headers[LANG] = "en-US";
    } else {
      headers[LANG] = "de-DE";
    }
    try {
      Dio dio = Dio(
        BaseOptions(
          baseUrl: BASE_URL,
          connectTimeout: timeout,
          receiveTimeout: timeout,
          sendTimeout: timeout,
          headers: headers,
        ),
      );
      (dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate =
          (HttpClient client) {
        client.badCertificateCallback =
            (X509Certificate cert, String host, int port) => true;
        return client;
      };

      Response response = await dio.delete(Uri.encodeFull(resource),
          data: formData, queryParameters: queryParameters);
      print("URL: $BASE_URL$resource");
      print("BODY: ${formData.toString()}");
      print("Params: ${queryParameters.toString()}");
      print("HEADER: ${headers.toString()}");
      print("STATUS CODE: ${response.statusCode ?? 0}");
      print("RESPONSE: $response");
      return _buildResponseOut(response);
    } catch (_error) {
      DioError error = _error as DioError;
      print("BODY: ${formData.toString()}");
      print("Params: ${queryParameters.toString()}");
      print("HEADER: ${headers.toString()}");
      print("URL: $BASE_URL$resource");
      print(
          "STATUS CODE: ${error.response != null ? error.response!.statusCode : 0}");
      print("ERROR: ${error.response.toString()}");
      if (error.response == null) {
        return _buildErrorResponse(error);
      } else {
        return _buildResponseOut(error.response!);
      }
    }
  }

  static Future<ApiResponse> get(String resource,
      {int timeout = 30000,
      Map<String, String>? header,
      bool removeToken = false,
      Map<String, dynamic>? queryParameters}) async {
    await CacheHelper().init();
    var headers = header ?? {ACCEPT: APPLICATION_JSON};
    String token = CacheHelper().getDataString(key: "TOKEN") ?? "";
    if (!removeToken) {
      headers[AUTHORIZATION] = 'Bearer $token';
    }
    if (CacheHelper().getDataString(key: "lang") == null) {
      headers[LANG] = "en-US";
    } else if (CacheHelper().getDataString(key: "lang") == "en") {
      headers[LANG] = "en-US";
    } else {
      headers[LANG] = "de-DE";
    }

    try {
      Dio dio = Dio(
        BaseOptions(
          baseUrl: BASE_URL,
          connectTimeout: timeout,
          receiveTimeout: timeout,
          sendTimeout: timeout,
          headers: headers,
        ),
      );
      (dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate =
          (HttpClient client) {
        client.badCertificateCallback =
            (X509Certificate cert, String host, int port) => true;
        return client;
      };
      Response response = await dio.get(
        Uri.encodeFull(resource),
        queryParameters: queryParameters,
      );
      print("HEADER: ${headers.toString()}");
      print("Params: ${queryParameters.toString()}");
      print("URL: $BASE_URL$resource");
      print("RESPONSE: $response");

      return _buildResponseOut(response);
    } catch (_error) {
      DioError error = _error as DioError;
      print("HEADER: ${headers.toString()}");
      print("Params: ${queryParameters.toString()}");
      print("URL: $BASE_URL$resource");
      print("ERROR: ${error.response.toString()}");

      if (error.response == null) {
        return _buildErrorResponse(error);
      } else {
        return _buildResponseOut(error.response!);
      }
    }
  }

  static Future<ApiResponse> post(String resource,
      {dynamic formData,
      Map<String, dynamic>? headers,
      int? branchID,
      Map<String, dynamic>? queryParameters,
      int timeout = 60000,
      bool removeDeviceId = false,
      bool removeToken = false}) async {
    await CacheHelper().init();
    if (headers == null) headers = {};
    headers[ACCEPT] = APPLICATION_JSON;
    if (CacheHelper().getDataString(key: "lang") == null) {
      headers[LANG] = "en-US";
    } else if (CacheHelper().getDataString(key: "lang") == "en") {
      headers[LANG] = "en-US";
    } else {
      headers[LANG] = "de-DE";
    }
    String token = CacheHelper().getDataString(key: "TOKEN") ?? "";
    if (!removeToken) {
      headers[AUTHORIZATION] = 'Bearer $token';
    }
    try {
      Dio dio = Dio(
        BaseOptions(
          baseUrl: BASE_URL,
          connectTimeout: timeout,
          receiveTimeout: timeout,
          sendTimeout: timeout,
          headers: headers,
        ),
      );
      (dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate =
          (HttpClient client) {
        client.badCertificateCallback =
            (X509Certificate cert, String host, int port) => true;
        return client;
      };

      Response response = await dio.post(Uri.encodeFull(resource),
          data: formData, queryParameters: queryParameters);
      print("URL: $BASE_URL$resource");
      print("BODY: ${formData.toString()}");
      print("Params: ${queryParameters.toString()}");
      print("HEADER: ${headers.toString()}");
      print("STATUS CODE: ${response.statusCode ?? 0}");
      print("RESPONSE: $response");
      return _buildResponseOut(response);
    } catch (_error) {
      DioError error = _error as DioError;
      print("BODY: ${formData.toString()}");
      print("Params: ${queryParameters.toString()}");
      print("HEADER: ${headers.toString()}");
      print("URL: $BASE_URL$resource");
      print(
          "STATUS CODE: ${error.response != null ? error.response!.statusCode : 0}");
      print("ERROR: ${error.response.toString()}");
      if (error.response == null) {
        return _buildErrorResponse(error);
      } else {
        return _buildResponseOut(error.response!);
      }
    }
  }

  static Future<ApiResponse> put(String resource,
      {dynamic formData,
      Map<String, dynamic>? headers,
      int? branchID,
      Map<String, dynamic>? queryParameters,
      int timeout = 12000,
      bool removeDeviceId = false,
      bool removeToken = false}) async {
    await CacheHelper().init();
    if (headers == null) headers = {};
    headers[ACCEPT] = APPLICATION_JSON;
    String token = CacheHelper().getDataString(key: "TOKEN") ?? "";
    if (!removeToken) {
      headers[AUTHORIZATION] = 'Bearer $token';
    }
    if (CacheHelper().getDataString(key: "lang") == null) {
      headers[LANG] = "en-US";
    } else if (CacheHelper().getDataString(key: "lang") == "en") {
      headers[LANG] = "en-US";
    } else {
      headers[LANG] = "de-DE";
    }
    try {
      Dio dio = Dio(
        BaseOptions(
          baseUrl: BASE_URL,
          connectTimeout: timeout,
          receiveTimeout: timeout,
          sendTimeout: timeout,
          headers: headers,
        ),
      );
      (dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate =
          (HttpClient client) {
        client.badCertificateCallback =
            (X509Certificate cert, String host, int port) => true;
        return client;
      };

      Response response = await dio.put(Uri.encodeFull(resource),
          data: formData, queryParameters: queryParameters);
      print("URL: $BASE_URL$resource");
      print("BODY: ${formData.toString()}");
      print("Params: ${queryParameters.toString()}");
      print("HEADER: ${headers.toString()}");
      print("STATUS CODE: ${response.statusCode ?? 0}");
      print("RESPONSE: $response");
      return _buildResponseOut(response);
    } catch (_error) {
      DioError error = _error as DioError;
      print("BODY: ${formData.toString()}");
      print("Params: ${queryParameters.toString()}");
      print("HEADER: ${headers.toString()}");
      print("URL: $BASE_URL$resource");
      print(
          "STATUS CODE: ${error.response != null ? error.response!.statusCode : 0}");
      print("ERROR: ${error.response.toString()}");
      if (error.response == null) {
        return _buildErrorResponse(error);
      } else {
        return _buildResponseOut(error.response!);
      }
    }
  }

  static ApiResponse _buildResponseOut(Response response) {
    ApiResponse apiResponse = ApiResponse();
    if (response.statusCode == SUCCESS_STATUS_CODE ||
        response.statusCode == SUCCESS_STATUS_CODE2) {
      apiResponse.statusCode = SUCCESS_STATUS_CODE;
      apiResponse.status = response.data['status'] ?? "";
      apiResponse.message = response.data['message'] ?? "";
      apiResponse.body = response.data['data'];
      apiResponse.meta = response.data['meta'] ?? "";
    } else if (response.statusCode == UNAUTHORIZED_STATUS_CODE ||
        response.statusCode == 400) {
      apiResponse.statusCode = UNAUTHORIZED_STATUS_CODE;
      apiResponse.status = response.data['status'] ?? "";
      apiResponse.message = response.data['message'] ?? "";
      apiResponse.body = response.data['data'];
      // AppCommon.logout();
    } else {
      if (response.data is Map<String, dynamic>) {
        Map<String, dynamic> responseBody = response.data;
        apiResponse.statusCode = response.statusCode;

        String? msg = responseBody['message'];
        if (msg == null &&
            responseBody['data'] != null &&
            responseBody['data'] is Map) {
          msg = responseBody['data']['message'];
        }

        apiResponse.message = msg ?? 'هناك مشكله الرجاء المحاوله لاحقا';
        apiResponse.body = responseBody['data'];
      } else {
        apiResponse.statusCode = response.statusCode;
        apiResponse.message =
            response.data ?? "'هناك مشكله الرجاء المحاوله لاحقا'";
      }
    }
    return apiResponse;
  }

  static ApiResponse _buildErrorResponse(DioError error) {
    if (error.type.index == 0) {
      return ApiResponse(
        statusCode: INTERNET_ERROR_CODE,
        message: "افحص الانترنت الخاص بك",
      );
    }
    if (error.error is SocketException) {
      return ApiResponse(
        statusCode: INTERNET_ERROR_CODE,
        message: "افحص الانترنت الخاص بك",
      );
    }
    if (error is TimeoutException) {
      return ApiResponse(
        statusCode: INTERNET_ERROR_CODE,
        message: "افحص الانترنت الخاص بك",
      );
    }
    if (error.response != null && error.response!.statusCode == 406) {
      return ApiResponse(
        statusCode: INTERNET_ERROR_CODE,
        message: "افحص الانترنت الخاص بك",
      );
    } else {
      return ApiResponse(
        statusCode: SERVER_ERROR_CODE,
        message: "هناك مشكله",
      );
    }
  }
}
