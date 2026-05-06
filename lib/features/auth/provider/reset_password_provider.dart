import 'package:flutter/material.dart';

import '../../../constants/show_message.dart';
import '../../../core/methods/navigaton.dart';
import '../../../data/repository_model.dart';
import '../auth_repository.dart';
import '../screens/login_screen.dart';

class ResetPasswordProvider extends ChangeNotifier {
  bool isLoading = false;
  Future changePassword(
    String email,
    String password,
    String confirmPassword
  ) async {
    isLoading = true;
    notifyListeners();
    RepositoryModel repositoryModel = await AuthRepository().changePAssword(
      email: email,
      password: password,
      confirmPassword: confirmPassword,
    );
    isLoading = false;
    notifyListeners();
    if (repositoryModel.success) {
      showMessage(repositoryModel.message!);
      navigateAndFinish(const LoginScreen());
    } else {
      showMessage(repositoryModel.message!);
    }
  }
}
