import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/core/methods/status_request.dart';
import 'package:shebin_shop/data/repository_model.dart';
import 'package:shebin_shop/features/customer/models/order_modeld.dart';
import 'package:shebin_shop/features/customer/repository/order_repo.dart';

class OrdersProvider extends ChangeNotifier {
  List<OrderModel> pendingOrders = [];
  List<OrderModel> acceptedOrders = [];
  List<OrderModel> rejectedOrders = [];
  List<OrderModel> receivedOrders = [];
  bool isLoading = false;
  StatusRequest statusRequest = StatusRequest.initial;
  String? errorMessage;
  OrderModel? orderModel;
  getDeliveryMethods() async {
    pendingOrders = [];
    acceptedOrders = [];
    rejectedOrders = [];
    receivedOrders = [];
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel = await OrderReo().getOrders();
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
      notifyListeners();
      for (var element in repositoryModel.data['pending']) {
        pendingOrders.add(OrderModel.fromJson(element));
      }
      for (var element in repositoryModel.data['accepted']) {
        acceptedOrders.add(OrderModel.fromJson(element));
      }
      for (var element in repositoryModel.data['rejected']) {
        rejectedOrders.add(OrderModel.fromJson(element));
      }
      for (var element in repositoryModel.data['received']) {
        receivedOrders.add(OrderModel.fromJson(element));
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

  getOrderById(int orderID) async {
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel = await OrderReo().getOrderById(orderID);
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
      notifyListeners();
      orderModel = OrderModel.fromJson(repositoryModel.data);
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
