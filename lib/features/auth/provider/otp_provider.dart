
import 'package:flutter/material.dart';

import '../../../constants/show_message.dart';
import '../../../core/methods/navigaton.dart';
import '../../../data/repository_model.dart';
import '../auth_repository.dart';
import '../screens/login_screen.dart';
import '../screens/reset_password_screen.dart';

class OtpProvider extends ChangeNotifier {
  bool isLoading = false;
  Future verifyEmailOtp(
    String email,
    String otp,
  ) async {
    isLoading = true;
    notifyListeners();
    RepositoryModel repositoryModel = await AuthRepository().verifyEmailOtp(
      email: email,
      otp: otp,
    );
    isLoading = false;
    notifyListeners();
    if (repositoryModel.success) {
      showMessage(repositoryModel.message!);
      navigateAndFinish(LoginScreen());
    } else {
      showMessage(repositoryModel.message!);
    }
  }

  Future verifyPasswordOtp(
    String email,
    String otp,
  ) async {
    isLoading = true;
    notifyListeners();
    RepositoryModel repositoryModel = await AuthRepository().verifyOtp(
      email: email,
      otp: otp,
    );
    isLoading = false;
    notifyListeners();
    if (repositoryModel.success) {
      showMessage(repositoryModel.message!);
      navigateAndFinish(ResetPasswordScreen(
        email: email,
      ));
    } else {
      showMessage(repositoryModel.message!);
    }
  }

  Future resendPasswordOtp(String email) async {
    isLoading = true;
    notifyListeners();
    RepositoryModel repositoryModel = await AuthRepository().forgetPassword(
      email: email,
    );
    isLoading = false;
    notifyListeners();
    if (repositoryModel.success) {
      showMessage(repositoryModel.message!);
    } else {
      showMessage(repositoryModel.message!);
    }
  }
  Future resendEmailOtp(String email) async {
    isLoading = true;
    notifyListeners();
    RepositoryModel repositoryModel = await AuthRepository().resendEmailOtp(
      email: email,
    );
    isLoading = false;
    notifyListeners();
    if (repositoryModel.success) {
      showMessage(repositoryModel.message!);
    } else {
      showMessage(repositoryModel.message!);
    }
  }
}
