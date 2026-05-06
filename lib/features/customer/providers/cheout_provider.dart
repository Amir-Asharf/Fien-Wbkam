import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/constants/show_message.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/methods/status_request.dart';
import 'package:shebin_shop/data/repository_model.dart';
import 'package:shebin_shop/features/customer/models/delivery_method_model.dart';
import 'package:shebin_shop/features/customer/repository/checkout_repo.dart';
import 'package:shebin_shop/features/customer/screens/customer_nav_bar.dart';

class  ChekoutProvider extends ChangeNotifier {
  List<DeliveryMethodModel> deliveryMethodList = [];
  bool isLoading = false;
  StatusRequest statusRequest = StatusRequest.initial;
  String? errorMessage;
  getDeliveryMethods() async {
    deliveryMethodList = [];
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel = await CheckoutRepo().getDeliveryMethods();
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
      notifyListeners();
      for (var element in repositoryModel.data) {
        deliveryMethodList.add(DeliveryMethodModel.fromJson(element));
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
    }}

    createOrder(Map<String , dynamic> order)async{
      isLoading = true;
      notifyListeners();
      RepositoryModel repositoryModel = await CheckoutRepo().createOrder(order);
      if (repositoryModel.success) {
        isLoading = false;
        showSuccessMessage("تم انشاء الطلب بنجاح");
        navigateAndFinish(MainScreen());
        notifyListeners();
      } else {  
        isLoading = false;
        showErrorToast(repositoryModel.message ?? "هناك مشكله");
        notifyListeners();
      }
    }
    buyNow(Map<String , dynamic> order)async{
      isLoading = true;
      notifyListeners();
      RepositoryModel repositoryModel = await CheckoutRepo().buyNow(order);
      if (repositoryModel.success) {
        isLoading = false;
        showSuccessMessage("تم انشاء الطلب بنجاح");
        navigateAndFinish(MainScreen());
        notifyListeners();
      } else {  
        isLoading = false;
        showErrorToast(repositoryModel.message ?? "هناك مشكله");
        notifyListeners();
      }
    }
  
}