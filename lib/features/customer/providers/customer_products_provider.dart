import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/constants/show_message.dart';
import 'package:shebin_shop/core/methods/status_request.dart';
import 'package:shebin_shop/data/repository_model.dart';
import 'package:shebin_shop/features/customer/repository/customer_product_repo.dart';
import 'package:shebin_shop/features/vendor/models/product_model.dart';

class CustomerProductsProvider extends ChangeNotifier {
  StatusRequest statusRequest = StatusRequest.initial;
  List<ProductModel> allProducts = []; // Private list to store all products
  List<ProductModel> products = []; // Public list for filtered products
  String? errorMessage;
  String _searchQuery = '';

  getallProducts() async {
    allProducts = [];
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel =
        await CustomerProductRepo().getAllProducts();
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
       // Clear previous data
      for (var element in repositoryModel.data) {
        allProducts.add(ProductModel.fromJson(element));
      }
      // Apply current search filter
      _filterProducts();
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
  void searchProducts(String query) {
    _searchQuery = query.toLowerCase().trim();
    _filterProducts();
    notifyListeners();
  }

  void _filterProducts() {
    if (_searchQuery.isEmpty) {
      products = List.from(allProducts);
    } else {
      products = allProducts.where((product) {
        return product.name!.toLowerCase().contains(_searchQuery) ||
            (product.description?.toLowerCase().contains(_searchQuery) ?? false);
      }).toList();
    }
  }

  void clearSearch() {
    _searchQuery = '';
    _filterProducts();
    notifyListeners();
  }
bool isLoading = false;
  addProductToCart(ProductModel product , int quantity) async {
    isLoading = true;
    notifyListeners();
    RepositoryModel repositoryModel = await CustomerProductRepo().addToCart(
      productId: product.id!,
      quantity: quantity,
      productName: product.name!,
      productImage: product.productImages![0].imageUrl!,
      categoryName: product.categoryName!,
      productPrice: product.price!,
    );
    if (repositoryModel.success) {
      isLoading = false;
      notifyListeners();
      
      showSuccessMessage(repositoryModel.message ?? 'تمت الاضافه بنجاح');
    } else {
      isLoading = false;
      notifyListeners();
      showErrorToast(repositoryModel.message ?? 'حدث خطأ ما');
    }
  }
}
