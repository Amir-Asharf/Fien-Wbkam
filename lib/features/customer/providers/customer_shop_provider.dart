import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/core/methods/status_request.dart';
import 'package:shebin_shop/data/repository_model.dart';
import 'package:shebin_shop/features/customer/repository/custoer_shop_repo.dart';
import 'package:shebin_shop/features/super_admin/models/offer_model.dart';
import 'package:shebin_shop/features/super_admin/repository/admin_offers_repo.dart';
import 'package:shebin_shop/features/vendor/models/shop_model.dart';

class CustomerShopProvider extends ChangeNotifier {
  StatusRequest statusRequest = StatusRequest.initial;
  List<ShopModel> allShops = []; // Private list to store all shops
  List<ShopModel> shops = []; // Public list for filtered shops
  String? errorMessage;
  String _searchQuery = '';
  ShopModel? shopModel;
  List<ShopModel> categoryShops = [];
  List<OfferModel> offers = [];

  getOffers(int catID) async {
    offers = [];
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel =
        await AdminOffersRepo().getOffersByCatId(catID);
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

  getAlShopsByCatID(int catId) async {
    categoryShops.clear();
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel =
        await CustoerShopRepo().getShopsByCatId(catId);
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;

      for (var element in repositoryModel.data) {
        categoryShops.add(ShopModel.fromJson(element));
      }
      notifyListeners();
      await getOffers(catId);
    } else {
      log(repositoryModel.message ?? "sss");
      if (repositoryModel.statusCode == INTERNET_ERROR_CODE) {
        errorMessage = repositoryModel.message;
        statusRequest = StatusRequest.offlineFailure;
      } else {
        errorMessage = repositoryModel.message;
        statusRequest = StatusRequest.failure;
      }
      notifyListeners();
    }
  }

  getAllShops() async {
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel =
        await CustoerShopRepo().getAllAcceptedShops();
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
      allShops.clear(); // Clear previous data
      for (var element in repositoryModel.data) {
        allShops.add(ShopModel.fromJson(element));
      }
      // Apply current search filter
      _filterShops();
      notifyListeners();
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

  getShopById({required int shopId}) async {
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel =
        await CustoerShopRepo().getShopById(shopId);
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
      shopModel = ShopModel.fromJson(repositoryModel.data);
      notifyListeners();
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

  void searchShops(String query) {
    _searchQuery = query.toLowerCase().trim();
    _filterShops();
    notifyListeners();
  }

  void _filterShops() {
    if (_searchQuery.isEmpty) {
      shops = List.from(allShops);
    } else {
      shops = allShops.where((shop) {
        return shop.name!.toLowerCase().contains(_searchQuery) ||
            (shop.description?.toLowerCase().contains(_searchQuery) ?? false);
      }).toList();
    }
  }

  void clearSearch() {
    _searchQuery = '';
    _filterShops();
    notifyListeners();
  }
}
