import 'package:flutter/material.dart';
import 'package:shebin_shop/constants/show_message.dart';
import 'package:shebin_shop/data/repository_model.dart';
import 'package:shebin_shop/features/auth/auth_repository.dart';

import '../../../core/methods/navigaton.dart';
import '../screens/verification_screen.dart';

class ForgetPassProvider extends ChangeNotifier {
  bool isLoading = false;
  Future forgetPassword(String email) async {
    isLoading = true;
    notifyListeners();
    RepositoryModel repositoryModel = await AuthRepository().forgetPassword(
      email: email,
    );
    isLoading = false;
    notifyListeners();
    if (repositoryModel.success) {
      showSuccessMessage(repositoryModel.message!);
      navigateTo(VerificationScreen(email: email));
    } else {
      showErrorToast(repositoryModel.message!);
    }
  }
}
