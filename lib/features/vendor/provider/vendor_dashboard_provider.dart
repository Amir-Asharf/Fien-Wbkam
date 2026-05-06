import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/constants/show_message.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/methods/status_request.dart';
import 'package:shebin_shop/data/repository_model.dart';
import 'package:shebin_shop/features/customer/models/order_modeld.dart';
import 'package:shebin_shop/features/vendor/models/category_model.dart';
import 'package:shebin_shop/features/vendor/models/shop_model.dart';
import 'package:shebin_shop/features/vendor/repository/shop_repo.dart';
import 'package:shebin_shop/features/vendor/repository/vendor_dashboard_repo.dart';
import 'package:shebin_shop/features/vendor/screens/vendor_dashboard_screen.dart';

class VendorDashboardProvider extends ChangeNotifier {
  List<CategoryModel> categories = [];
  List<ShopModel> shops = [];

  // Orders lists - organized by status
  List<OrderModel> pendingOrders = [];
  List<OrderModel> acceptedOrders = [];
  List<OrderModel> rejectedOrders = [];
  List<OrderModel> receivedOrders = [];
  List<OrderModel> allOrders = [];

  // Selected order status filter (0=Pending, 1=Accepted, 2=Rejected, 3=Received)
  int selectedOrderStatus = 0; // 0 = Pending by default

  StatusRequest statusRequest = StatusRequest.initial;
  StatusRequest ordersStatusRequest = StatusRequest.initial;
  String? errorMessage;
  String? ordersErrorMessage;
  bool isLoading = false;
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

  getShops() async {
    shops = [];
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel =
        await VendorDashboardRepo().getVendorShops();
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
      notifyListeners();
      for (var element in repositoryModel.data) {
        shops.add(ShopModel.fromJson(element));
      }
    } else {
      log(repositoryModel.message ?? "sss");
      if (repositoryModel.statusCode == INTERNET_ERROR_CODE) {
        errorMessage = repositoryModel.message;
        statusRequest = StatusRequest.offlineFailure;
        shops = [];
        notifyListeners();
      } else if (repositoryModel.statusCode == SERVER_ERROR_CODE) {
        errorMessage = repositoryModel.message;
        statusRequest = StatusRequest.failure;
        shops = [];
        notifyListeners();
      } else {
        errorMessage = repositoryModel.message;
        statusRequest = StatusRequest.failure;
        shops = [];
        notifyListeners();
      }
    }
  }

  deleteShop({
    required int shopId,
  }) async {
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel =
        await ShopRepo().deleteShop(shopId: shopId);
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

  /// Get all orders for all vendor shops with current status filter
  Future<void> getOrdersForAllShops() async {
    if (shops.isEmpty) return;

    ordersStatusRequest = StatusRequest.loading;
    notifyListeners();

    allOrders = [];

    try {
      for (var shop in shops) {
        if (shop.id != null) {
          RepositoryModel repositoryModel = await VendorDashboardRepo()
              .getOrdersByShopId(
                  shopId: shop.id!, orderStatus: selectedOrderStatus);

          if (repositoryModel.success && repositoryModel.data != null) {
            // Safely parse the data - ensure it's a list
            final data = repositoryModel.data;
            if (data is List) {
              for (var element in data) {
                if (element is Map<String, dynamic>) {
                  try {
                    allOrders.add(OrderModel.fromJson(element));
                  } catch (parseError) {
                    log("Error parsing order: $parseError");
                  }
                }
              }
            }
          }
        }
      }

      // Sort by order date (newest first)
      allOrders.sort((a, b) {
        if (a.orderDate == null && b.orderDate == null) return 0;
        if (a.orderDate == null) return 1;
        if (b.orderDate == null) return -1;
        return b.orderDate!.compareTo(a.orderDate!);
      });

      ordersStatusRequest = StatusRequest.success;
      notifyListeners();
    } catch (e) {
      log("Error fetching orders: $e");
      ordersErrorMessage = "حدث خطأ في جلب الطلبات";
      ordersStatusRequest =
          StatusRequest.success; // Still show success but with empty list
      notifyListeners();
    }
  }

  /// Change order status filter and refresh orders
  void changeOrderStatusFilter(int status) {
    selectedOrderStatus = status;
    notifyListeners();
    getOrdersForAllShops();
  }

  /// Get status label in Arabic (0=Pending, 1=Accepted, 2=Rejected, 3=Received)
  String getOrderStatusLabel(int status) {
    switch (status) {
      case 0:
        return 'قيد الانتظار';
      case 1:
        return 'مقبول';
      case 2:
        return 'مرفوض';
      case 3:
        return 'مستلم';
      default:
        return 'غير معروف';
    }
  }

  /// Get total orders count
  int get totalOrdersCount => allOrders.length;

  /// Change order status (Accept, Reject, etc.)
  /// Status values: 0 = Pending, 1 = Accepted, 2 = Rejected, 3 = Received
  Future<bool> changeOrderStatus(
      {required int orderId, required int newStatus}) async {
    isLoading = true;
    notifyListeners();

    try {
      RepositoryModel repositoryModel = await VendorDashboardRepo()
          .changeOrderStatus(orderId: orderId, orderStatus: newStatus);

      isLoading = false;
      notifyListeners();

      if (repositoryModel.success) {
        showMessage(repositoryModel.message ?? 'تم تغيير حالة الطلب بنجاح');
        // Refresh orders list
        await getOrdersForAllShops();
        return true;
      } else {
        showErrorToast(repositoryModel.message ?? 'فشل في تغيير حالة الطلب');
        return false;
      }
    } catch (e) {
      isLoading = false;
      notifyListeners();
      log("Error changing order status: $e");
      showErrorToast('حدث خطأ في تغيير حالة الطلب');
      return false;
    }
  }

  /// Accept order (change status to 1)
  Future<bool> acceptOrder(int orderId) async {
    return await changeOrderStatus(orderId: orderId, newStatus: 1);
  }

  /// Reject order (change status to 2)
  Future<bool> rejectOrder(int orderId) async {
    return await changeOrderStatus(orderId: orderId, newStatus: 2);
  }

  /// Mark order as received (change status to 3)
  Future<bool> markOrderReceived(int orderId) async {
    return await changeOrderStatus(orderId: orderId, newStatus: 3);
  }
}
