import 'package:flutter/material.dart';
import 'package:shebin_shop/constants/cache_helper.dart';
import 'package:shebin_shop/features/customer/repository/profile_repo.dart';

import '../../../constants/show_message.dart';
import '../../../core/methods/navigaton.dart';
import '../../../data/repository_model.dart';
import '../../auth/screens/login_screen.dart';

class ChangePasswordProvider extends ChangeNotifier {
  bool isLoading = false;
  Future changePassword(
    String oldPassword,
    String newPassword
  ) async {
    isLoading = true;
    notifyListeners();
    RepositoryModel repositoryModel = await ProfileRepo().changePassword(
      oldPassword: oldPassword,
      newPassword: newPassword,
    );
    isLoading = false;
    notifyListeners();
    if (repositoryModel.success) {
      showMessage(repositoryModel.message!);
      CacheHelper().clearData();
      navigateAndFinish(const LoginScreen());
    } else {
      showMessage(repositoryModel.message!);
    }
  }
}
