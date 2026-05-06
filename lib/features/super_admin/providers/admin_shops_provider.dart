import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/constants/show_message.dart';
import 'package:shebin_shop/core/methods/status_request.dart';
import 'package:shebin_shop/data/repository_model.dart';
import 'package:shebin_shop/features/super_admin/repository/admin_shops_repo.dart';
import 'package:shebin_shop/features/vendor/models/shop_model.dart';

class AdminShopsProvider extends ChangeNotifier {
  List<ShopModel> pendingShops = [];
  List<ShopModel> approvedShops = [];
  List<ShopModel> rejectedShops = [];
  StatusRequest statusRequest = StatusRequest.initial;
  String? errorMessage;
  bool isLoading = false;

  getShops() async {
    pendingShops = [];
    approvedShops = [];
    rejectedShops = [];
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel = await AdminShopsRepo().getAllShops();
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
      notifyListeners();
      for (var element in repositoryModel.data['pending']) {
        pendingShops.add(ShopModel.fromJson(element));
      }
      for (var element in repositoryModel.data['accepted']) {
        approvedShops.add(ShopModel.fromJson(element));
      }
      for (var element in repositoryModel.data['rejected']) {
        rejectedShops.add(ShopModel.fromJson(element));
      }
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

  acceptShop(int shopId)async{
    isLoading = true;
    notifyListeners();
    RepositoryModel repositoryModel = await AdminShopsRepo().acceptShop(shopId: shopId);
    isLoading = false;
    notifyListeners();
    if (repositoryModel.success) {
      showSuccessMessage("تم الموافقة على المتجر بنجاح");
     await getShops();
    } else {
      showErrorToast(repositoryModel.message ?? "حدث خطأ ما");
    }
  }
  rejectShop(int shopId)async{
    isLoading = true;
    notifyListeners();
    RepositoryModel repositoryModel = await AdminShopsRepo().rejectShop(shopId: shopId);
    isLoading = false;
    notifyListeners();
    if (repositoryModel.success) {
      showSuccessMessage("تم رفض المتجر بنجاح");
     await getShops();
    } else {
      showErrorToast(repositoryModel.message ?? "حدث خطأ ما");
    }
  }
}
