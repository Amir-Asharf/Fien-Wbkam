import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/constants/show_message.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/methods/status_request.dart';
import 'package:shebin_shop/data/repository_model.dart';
import 'package:shebin_shop/features/super_admin/models/offer_model.dart';
import 'package:shebin_shop/features/super_admin/models/shop_list_model.dart';
import 'package:shebin_shop/features/super_admin/repository/admin_offers_repo.dart';
import 'package:shebin_shop/features/super_admin/screens/super_admin_dashboard.dart';

class AdminOffersProvider extends ChangeNotifier {
  List<ShopLisModel> shops = [];
  StatusRequest statusRequest = StatusRequest.initial;
  String? errorMessage;
  bool isLoading = false;
  // Shop selection
  String? selectedShop;
  int? selectedShopId;

  // Product selection
  String? selectedProduct;
  int? selectedProductId;

 // Selected shop model for easy access
  ShopLisModel? selectedShopModel;

  // Update selected shop and reset product selection
  updateSelectedShop(String shopName) {
    selectedShop = shopName;
    selectedShopId = shops.firstWhere((element) => element.shopName == selectedShop).shopId;
    
    // Reset product selection when shop changes
    selectedProduct = null;
    selectedProductId = null;
    
    // Update selected shop model for easy access
    selectedShopModel = shops.firstWhere((shop) => shop.shopId == selectedShopId);
    
    notifyListeners();
  }

  // Update selected product
  updateSelectedProduct(String productName) {
    selectedProduct = productName;
    
    // Find the selected shop and get the product ID
    ShopLisModel selectedShopModel = shops.firstWhere((shop) => shop.shopId == selectedShopId);
    ProductList selectedProductModel = selectedShopModel.productList!.firstWhere((product) => product.name == selectedProduct);
    selectedProductId = selectedProductModel.id;
    
    notifyListeners();
  }

  // Get products for the selected shop
  List<String> getProductsForSelectedShop() {
    if (selectedShopId == null) return [];
    
    ShopLisModel selectedShopModel = shops.firstWhere((shop) => shop.shopId == selectedShopId);
    
    if (selectedShopModel.productList == null || selectedShopModel.productList!.isEmpty) {
      return [];
    }
    
    return selectedShopModel.productList!.map((product) => product.name!).toList();
  }

  getShops() async {
    shops = [];
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel =
        await AdminOffersRepo().getShopsWithProducts();
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
      notifyListeners();
      for (var element in repositoryModel.data) {
        shops.add(ShopLisModel.fromJson(element));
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

  addOffer({
    required int productId,
    required String description,
    required String imageurl,
    required String discountPercentage,
    required String totalPrice,
    required String startDate,
    required String endDate,
  }) async {
    isLoading = true;
    notifyListeners();
    RepositoryModel repositoryModel = await AdminOffersRepo().addOffer(
        productId: productId,
        description: description,
        imageurl: imageurl,
        discountPercentage: discountPercentage,
        totalPrice: totalPrice,
        startDate: startDate,
        endDate: endDate);
    isLoading = false;
    notifyListeners();
    if (repositoryModel.success) {
      showSuccessMessage(repositoryModel.message ?? "تم اضافه العرض بنجاح");
      navigateAndFinish(SuperAdminDashboard());
    } else {
      showErrorToast(repositoryModel.message ?? "حدث خطأ ما");
    }
  }

  deleteOffer(int offerId)async{
    isLoading = true;
    notifyListeners();
    RepositoryModel repositoryModel = await AdminOffersRepo().deleteOffer(offerId: offerId);
    isLoading = false;
    notifyListeners();
    if(repositoryModel.success){
      showSuccessMessage(repositoryModel.message ?? "تم حذف العرض بنجاح");
      await getOffers();
    }else{
      showErrorToast(repositoryModel.message ?? "حدث خطأ ما");
    }
  }

  List<OfferModel> offers = [];
  getOffers() async {
    offers = [];
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel =
        await AdminOffersRepo().getOffers();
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
}
