import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/constants/show_message.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/methods/status_request.dart';
import 'package:shebin_shop/data/repository_model.dart';
import 'package:shebin_shop/features/vendor/models/product_model.dart';
import 'package:shebin_shop/features/vendor/repository/product_repo.dart';
import 'package:shebin_shop/features/vendor/screens/vendor_dashboard_screen.dart';

class ProductProvider extends ChangeNotifier {
  StatusRequest statusRequest = StatusRequest.initial;
  StatusRequest updateImageStatus = StatusRequest.initial;
  String? errorMessage;
  bool isLoading = false;
  ProductModel? productModel;
  File? selectedImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> pickImage(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text('اختيار من المعرض'),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? image = await _picker.pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 80,
                  );
                  if (image != null) {
                    selectedImage = File(image.path);
                    notifyListeners();
                  }
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_camera),
                title: Text('التقاط صورة'),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? image = await _picker.pickImage(
                    source: ImageSource.camera,
                    imageQuality: 80,
                  );
                  if (image != null) {
                    selectedImage = File(image.path);
                    notifyListeners();
                  }
                },
              ),
              if (selectedImage != null)
                ListTile(
                  leading: Icon(Icons.delete, color: Colors.red),
                  title: Text('إلغاء الصورة المحددة'),
                  onTap: () {
                    Navigator.pop(context);
                    selectedImage = null;
                    notifyListeners();
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  addProduct({
    required String productName,
    required String productDetails,
    required String productPrice,
    required int categoryId,
    required int shopId,
    required String imagePath,
  }) async {
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel = await ProductRepo().addProduct(
      productName: productName,
      productDetails: productDetails,
      productPrice: productPrice,
      categoryId: categoryId,
      shopId: shopId,
    );
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
      notifyListeners();
      await uploadProductImage(
          productId: repositoryModel.data['id'], imagePath: imagePath);
    } else {
      statusRequest = StatusRequest.failure;
      notifyListeners();
      log(repositoryModel.message ?? "sss");
      showErrorToast(repositoryModel.message!);
    }
  }

  editProduct({
    required String productName,
    required String productDetails,
    required String productPrice,
    required int shopId,
    required int productId,
  }) async {
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel = await ProductRepo().editProduct(
        productName: productName,
        productDetails: productDetails,
        productPrice: productPrice,
        productId: productId,
        shopId: shopId);
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
      notifyListeners();
      navigateAndFinish(VendorDashboardScreen());
    } else {
      statusRequest = StatusRequest.failure;
      notifyListeners();
      log(repositoryModel.message ?? "sss");
      showErrorToast(repositoryModel.message!);
    }
  }

  uploadProductImage({
    required int productId,
    required String imagePath,
  }) async {
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel = await ProductRepo().addProductImage(
      imagePath: imagePath,
      productId: productId,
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

  updateProductImage({
    required int imageId,
    required String imagePath,
  }) async {
    updateImageStatus = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel = await ProductRepo()
        .updateProductImage(imagePath: imagePath, imageId: imageId);
    if (repositoryModel.success) {
      updateImageStatus = StatusRequest.success;
      selectedImage = null;
      notifyListeners();
      showMessage(repositoryModel.message!);
      await getProductById(productModel!.id!);
    } else {
      updateImageStatus = StatusRequest.failure;
      notifyListeners();
      log(repositoryModel.message ?? "sss");
      showErrorToast(repositoryModel.message!);
    }
  }

  deleteProduct({required int productId}) async {
    isLoading = true;
    notifyListeners();
    RepositoryModel repositoryModel =
        await ProductRepo().deleteProduct(productId: productId);
    if (repositoryModel.success) {
      isLoading = false;
      notifyListeners();
      showMessage(repositoryModel.message!);
      navigateAndFinish(VendorDashboardScreen());
    } else {
      isLoading = false;
      notifyListeners();
      log(repositoryModel.message ?? "sss");
      showErrorToast(repositoryModel.message!);
    }
  }

  getProductById(int productId) async {
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel =
        await ProductRepo().getProductById(id: productId);
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
      notifyListeners();
      productModel = ProductModel.fromJson(repositoryModel.data);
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
