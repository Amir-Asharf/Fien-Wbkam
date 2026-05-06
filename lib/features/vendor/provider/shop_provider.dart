import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/constants/show_message.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/methods/status_request.dart';
import 'package:shebin_shop/data/repository_model.dart';
import 'package:shebin_shop/features/vendor/models/category_model.dart';
import 'package:shebin_shop/features/vendor/models/shop_model.dart';
import 'package:shebin_shop/features/vendor/repository/shop_repo.dart';
import 'package:shebin_shop/features/vendor/screens/vendor_dashboard_screen.dart';

class ShopProvider extends ChangeNotifier {
  List<CategoryModel> categories = [];
  StatusRequest statusRequest = StatusRequest.initial;
  String? errorMessage;
  bool isLoading = false;
  ShopModel? shopModel;
  getCategories() async {
    categories = [];
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel = await ShopRepo().getCategories();
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
      notifyListeners();
      for (var element in repositoryModel.data) {
        categories.add(CategoryModel.fromJson(element));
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

  getShopById(int shopId) async {
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel = await ShopRepo().getShopById(shopId);
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
      notifyListeners();
      shopModel = ShopModel.fromJson(repositoryModel.data);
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

  addShop({
    required String shopName,
    required String shopDetails,
    required String phoneNumber,
    required String whatsNumber,
    required String shopImage,
    required String facebookLink,
    required int mainCategoryId,
  }) async {
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel = await ShopRepo().addShop(
      shopName: shopName,
      shopDetails: shopDetails,
      phoneNumber: phoneNumber,
      whatsNumber: whatsNumber,
      shopImage: shopImage,
      mainCategoryId: mainCategoryId,
      facebookLink: facebookLink,
    );
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
      notifyListeners();
      showMessage(repositoryModel.message!);
      navigateAndFinish(VendorDashboardScreen());
    } else {
      statusRequest = StatusRequest.failure;
      notifyListeners();
      log(repositoryModel.message ?? "sss");
      showErrorToast(repositoryModel.message!);
    }
  }

  editShop({
    required String shopName,
    required String shopDetails,
    required String phoneNumber,
    required String whatsNumber,
    required String facebookLink,
    String? shopImage,
    required int shopId,
  }) async {
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel = await ShopRepo().editShop(
      shopId: shopId,
      shopName: shopName,
      shopDetails: shopDetails,
      phoneNumber: phoneNumber,
      whatsNumber: whatsNumber,
      shopImage: shopImage,
      facebookLink: facebookLink,
    );
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
      notifyListeners();
      showMessage(repositoryModel.message!);
      navigateAndFinish(VendorDashboardScreen());
    } else {
      statusRequest = StatusRequest.failure;
      notifyListeners();
      log(repositoryModel.message ?? "sss");
      showErrorToast(repositoryModel.message!);
    }
  }
}
