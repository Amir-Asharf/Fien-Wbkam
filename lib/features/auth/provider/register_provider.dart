import 'package:flutter/material.dart';

import '../../../constants/show_message.dart';
import '../../../core/methods/navigaton.dart';
import '../../../data/repository_model.dart';
import '../auth_repository.dart';
import '../screens/login_screen.dart';

class RegisterProvider extends ChangeNotifier {
  bool isLoading = false;
  
 
  Future createAccount(
      String firstName,
      String lastNAme,
      String email,
      String password,
      String role,
      String phone,) async {
    isLoading = true;
    notifyListeners();
    RepositoryModel repositoryModel =
        await AuthRepository().createAccount(
      firstName: firstName,
      lastName: lastNAme,
      email: email,
      password: password,
      role: role,
      phoneNumber: phone,
    );
    isLoading = false;
    notifyListeners();
    if (repositoryModel.success) {
      showMessage(repositoryModel.message!);
      navigateTo(LoginScreen());
    } else {
      showMessage(repositoryModel.message!);
    }
  }
}
