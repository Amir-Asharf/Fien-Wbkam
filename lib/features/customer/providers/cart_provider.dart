import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/core/methods/status_request.dart';
import 'package:shebin_shop/data/repository_model.dart';
import 'package:shebin_shop/features/customer/models/cart_model.dart';
import 'package:shebin_shop/features/customer/repository/cart_repo.dart';
import 'package:shebin_shop/features/notifications/notifications_provider.dart';
import 'package:shebin_shop/main.dart';

class CartProvider extends ChangeNotifier {
  CartModel? cartModel;
  StatusRequest statusRequest = StatusRequest.initial;
  String? errorMessage;
  bool isLoading = false;
  
  getCartData() async {
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel = await CartRepo().getBasket();
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
      notifyListeners();
      cartModel = CartModel.fromJson(repositoryModel.data);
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

  updateCartItem({
    required String basketId,
    required int itemId,
    required int newQuantity,
  }) async {
    if (cartModel?.items == null) return;

    // Find the item and store its previous state
    final itemIndex = cartModel!.items!.indexWhere((item) => item.id == itemId);
    if (itemIndex == -1) return;

    final item = cartModel!.items![itemIndex];
    final previousQuantity = item.quantity ?? 0;
    final previousTotalPrice = item.totalPrice ?? 0.0;
    final previousCartTotalPrice = cartModel!.totalPrice ?? 0.0;

    // If new quantity is 0, remove the item
    if (newQuantity <= 0) {
      // Remove item from list optimistically
      cartModel!.items!.removeAt(itemIndex);
      // Update total price
      cartModel!.totalPrice = (cartModel!.totalPrice ?? 0.0) - previousTotalPrice;
      notifyListeners();

      // Call remove API
      RepositoryModel repositoryModel = await CartRepo().removeCartItem(
        basketId: basketId,
        itemId: itemId,
      );
      await Provider.of<NotificationsProvider>(navigatorKey.currentContext!, listen: false).getUnreadNotificationsCount();

      if (!repositoryModel.success) {
        // Revert changes on failure
        cartModel!.items!.insert(itemIndex, item);
        cartModel!.totalPrice = previousCartTotalPrice;
        notifyListeners();
        
        // Show error message
        _showErrorMessage(repositoryModel.message ?? "فشل في حذف المنتج");
      }
    } else {
      // Update quantity optimistically
      final pricePerUnit = (item.price ?? 0.0);
      final newTotalPrice = pricePerUnit * newQuantity;
      final priceDifference = newTotalPrice - previousTotalPrice;

      item.quantity = newQuantity;
      item.totalPrice = newTotalPrice;
      cartModel!.totalPrice = (cartModel!.totalPrice ?? 0.0) + priceDifference;
      notifyListeners();

      // Call edit API
      RepositoryModel repositoryModel = await CartRepo().editCartItem(
        basketId: basketId,
        itemId: itemId,
        newQuantity: newQuantity,
      );

      if (!repositoryModel.success) {
        // Revert changes on failure
        item.quantity = previousQuantity;
        item.totalPrice = previousTotalPrice;
        cartModel!.totalPrice = previousCartTotalPrice;
        notifyListeners();
        
        // Show error message
        _showErrorMessage(repositoryModel.message ?? "فشل في تحديث المنتج");
      }
    }
  }

  // Helper method to show error messages
  void _showErrorMessage(String message) {
    // You can implement your preferred way to show error messages
    // For example: using a toast, snackbar, or dialog
    log("Cart Error: $message");
    // If you have a context available, you can show a snackbar:
    // ScaffoldMessenger.of(context).showSnackBar(
    //   SnackBar(content: Text(message)),
    // );
  }

  // Legacy methods for backward compatibility
  editCartItem({
    required String basketId,
    required int itemId,
    required int newQuantity,
  }) async {
    await updateCartItem(
      basketId: basketId,
      itemId: itemId,
      newQuantity: newQuantity,
    );
  }

  removeCartItem({
    required String basketId,
    required int itemId,
  }) async {
    await updateCartItem(
      basketId: basketId,
      itemId: itemId,
      newQuantity: 0,
    );
  }
}