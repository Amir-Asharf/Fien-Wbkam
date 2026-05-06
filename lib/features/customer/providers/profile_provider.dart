import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/constants/cache_helper.dart';
import 'package:shebin_shop/constants/show_message.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/methods/status_request.dart';
import 'package:shebin_shop/data/repository_model.dart';
import 'package:shebin_shop/features/customer/models/profile_modeld.dart';
import 'package:shebin_shop/features/customer/repository/profile_repo.dart';
import 'package:shebin_shop/features/customer/screens/customer_nav_bar.dart';

class ProfileProvider extends ChangeNotifier {
  bool isLoading = false;
  bool isUploadingPhoto = false;
  StatusRequest statusRequest = StatusRequest.initial;
  String? errorMessage;
  ProfileModel? profileModel;
  String aboutApp = '';
  getProfileData() async {
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel = await ProfileRepo().getProfileData();
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
      notifyListeners();
      profileModel = ProfileModel.fromJson(repositoryModel.data);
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

  aboutAppMessage() async {
    statusRequest = StatusRequest.loading;
    notifyListeners();
    RepositoryModel repositoryModel = await ProfileRepo().aboutApp();
    if (repositoryModel.success) {
      statusRequest = StatusRequest.success;
      notifyListeners();
      aboutApp = repositoryModel.data;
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

  Future updateProfile({
    required String firstName,
    required String lastName,
    required String phoneNumber,
  }) async {
    isLoading = true;
    notifyListeners();
    RepositoryModel repositoryModel = await ProfileRepo().updateUSerData(
      firstName: firstName,
      lastName: lastName,
      phoneNumber: phoneNumber,
    );
    isLoading = false;
    notifyListeners();
    if (repositoryModel.success) {
      showMessage(repositoryModel.message!);
      CacheHelper().saveData(key: 'userName', value: "$firstName $lastName");
      navigateAndFinish(MainScreen());
    } else {
      showMessage(repositoryModel.message!);
    }
  }

  /// Upload profile photo
  Future<bool> uploadProfilePhoto({required String imagePath}) async {
    isUploadingPhoto = true;
    notifyListeners();

    RepositoryModel repositoryModel = await ProfileRepo().uploadProfilePhoto(
      imagePath: imagePath,
    );

    isUploadingPhoto = false;
    notifyListeners();

    if (repositoryModel.success) {
      showMessage(repositoryModel.message ?? "تم رفع الصورة بنجاح");
      // Refresh profile data to get the new photo URL
      await getProfileData();
      // Also update cached profile photo
      if (profileModel?.profilePhoto != null) {
        CacheHelper()
            .saveData(key: 'profilePhoto', value: profileModel!.profilePhoto);
      }
      return true;
    } else {
      showMessage(repositoryModel.message ?? "فشل في رفع الصورة");
      return false;
    }
  }
}
