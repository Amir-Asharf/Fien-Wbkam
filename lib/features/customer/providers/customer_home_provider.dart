import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/core/methods/check_if_is_login.dart';
import 'package:shebin_shop/core/methods/status_request.dart';
import 'package:shebin_shop/data/repository_model.dart';
import 'package:shebin_shop/features/customer/repository/customer_home_repo.dart';
import 'package:shebin_shop/features/customer/repository/customer_product_repo.dart';
import 'package:shebin_shop/features/super_admin/models/offer_model.dart';
import 'package:shebin_shop/features/super_admin/repository/admin_offers_repo.dart';
import 'package:shebin_shop/features/vendor/models/category_model.dart';
import 'package:shebin_shop/features/vendor/models/product_model.dart';
import 'package:shebin_shop/features/wheel/weal_screen.dart';
import 'package:shebin_shop/features/wheel/whell_model.dart';
import 'package:shebin_shop/features/wheel/whell_repo.dart';
import 'package:shebin_shop/main.dart';

class CustomerHomeProvider extends ChangeNotifier {
  List<CategoryModel> categories = [];
  List<OfferModel> offers = [];
  List<ProductModel> products = [];
  StatusRequest statusRequest = StatusRequest.initial;
  String? errorMessage;

  getHomeData() async {
    await Future.wait<void>([
      getCategories(),
      getOffers(),
      getProducts(),
      checkIsLogin() ? getWheelData() : null,
    ]);
  }

  getCategories() async {
    categories = [];
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel = await CustomerHomeRepo().getCategories();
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

  getOffers() async {
    offers = [];
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel = await AdminOffersRepo().getOffers();
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
      notifyListeners();
      for (var element in repositoryModel.data) {
        offers.add(OfferModel.fromJson(element));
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

  getProducts() async {
    products = [];
    RepositoryModel repositoryModel =
        await CustomerProductRepo().getAllProducts();
    if (repositoryModel.success) {
      for (var element in repositoryModel.data) {
        products.add(ProductModel.fromJson(element));
      }
      notifyListeners();
    }
  }

  WheelModel wheelModel = WheelModel();
  getWheelData() async {
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel = await WheelRepo().spinWheel();
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
      notifyListeners();
      wheelModel = WheelModel.fromJson(repositoryModel.data);
      if (wheelModel.prizes!.isNotEmpty) {
        showDialog(
          context: navigatorKey.currentContext!,
          barrierDismissible: true,
          builder: (context) {
            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: LuckWheelWidget(wheelModel: wheelModel),
            );
          },
        );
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
}
