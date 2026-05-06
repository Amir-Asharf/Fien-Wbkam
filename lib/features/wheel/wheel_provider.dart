import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/core/methods/status_request.dart';
import '../../data/repository_model.dart';
import 'package:shebin_shop/features/wheel/whell_model.dart';
import 'package:shebin_shop/features/wheel/whell_repo.dart';

class WheelProvider extends ChangeNotifier {
  // List<CategoryModel> categories = [];
  StatusRequest statusRequest = StatusRequest.initial;
  String? errorMessage;
  bool isLoading = false;
  WheelModel wheelModel = WheelModel();
  getWheelData() async {
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel = await WheelRepo().spinWheel();
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
      notifyListeners();
      wheelModel = WheelModel.fromJson(repositoryModel.data);
    } else {
      log(repositoryModel.message ?? "sss");
      if (repositoryModel.statusCode == INTERNET_ERROR_CODE) {
        errorMessage = repositoryModel.message;
        statusRequest = StatusRequest.offlineFailure;
        notifyListeners();
      } else if (repositoryModel.statusCode == SERVER_ERROR_CODE) {
        errorMessage = repositoryModel.message;
        statusRequest = StatusRequest.failure;
        notifyListeners();
      } else {
        errorMessage = repositoryModel.message;
        statusRequest = StatusRequest.failure;
        notifyListeners();
      }
    }
  }
}
