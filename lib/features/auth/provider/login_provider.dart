import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/features/notifications/notifications_provider.dart';
import 'package:shebin_shop/features/customer/screens/customer_nav_bar.dart';
import 'package:shebin_shop/features/super_admin/screens/super_admin_dashboard.dart';
import 'package:shebin_shop/features/vendor/screens/vendor_dashboard_screen.dart';
import 'package:shebin_shop/main.dart';

import '../../../constants/cache_helper.dart';
import '../../../constants/show_message.dart';
import '../../../data/repository_model.dart';
import '../auth_repository.dart';

class LoginProvider extends ChangeNotifier {
  bool isLoading = false;
  Future login(
    String email,
    String password,
  ) async {
    isLoading = true;
    notifyListeners();
    RepositoryModel repositoryModel = await AuthRepository().login(
      email: email,
      password: password,
    );
    isLoading = false;
    notifyListeners();
    if (repositoryModel.success) {
      _handleSuccess(repositoryModel);
    } else {
      showMessage(repositoryModel.message!);
    }
  }

  Future googleLogin() async {
    isLoading = true;
    notifyListeners();
    try {
      // TODO: Replace this with your actual Web Client ID from Google Cloud Console
      // Get it from: https://console.cloud.google.com/apis/credentials
      // It should look like: "xxxxxxxxxxxx-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx.apps.googleusercontent.com"
      const String serverClientId =
          '1015112632274-6ab6sm347v87p56qm7suh8q3mhsekpqs.apps.googleusercontent.com';

      // Get the singleton instance
      final googleSignIn = GoogleSignIn.instance;

      // Initialize with serverClientId (required for Android to get ID token)
      await googleSignIn.initialize(serverClientId: serverClientId);

      // Authenticate the user
      final googleUser = await googleSignIn.authenticate();

      // Get authentication details including ID token
      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        isLoading = false;
        notifyListeners();
        showMessage("Failed to get Google ID Token");
        return;
      }

      RepositoryModel repositoryModel = await AuthRepository().googleSignIn(
        idToken: idToken,
      );

      isLoading = false;
      notifyListeners();

      if (repositoryModel.success) {
        _handleSuccess(repositoryModel);
      } else {
        showMessage(repositoryModel.message!);
      }
    } catch (e) {
      isLoading = false;
      notifyListeners();
      showMessage(e.toString());
    }
  }

  void _handleSuccess(RepositoryModel repositoryModel) {
    CacheHelper().saveData(key: 'TOKEN', value: repositoryModel.data['token']);
    CacheHelper().saveData(key: 'email', value: repositoryModel.data['email']);
    CacheHelper().saveData(
        key: 'userName',
        value:
            "${repositoryModel.data['firstName']} ${repositoryModel.data['lastName']}");
    CacheHelper()
        .saveData(key: 'userImage', value: repositoryModel.data['userImage']);
    CacheHelper().saveData(key: 'userId', value: repositoryModel.data['id']);
    CacheHelper()
        .saveData(key: 'role', value: repositoryModel.data['roles'][0]);

    final successMessage = repositoryModel.message!;
    final userRole = repositoryModel.data['roles'][0];

    // Use WidgetsBinding to safely navigate after the frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = navigatorKey.currentContext;
      if (context == null) return;

      // Clear any existing SnackBars before navigation
      ScaffoldMessenger.of(context).clearSnackBars();

      if (userRole == "Member") {
        Provider.of<NotificationsProvider>(context, listen: false)
            .getUnreadNotificationsCount();
        navigateAndFinish(MainScreen());
      } else if (userRole == "SuperAdmin") {
        navigateAndFinish(SuperAdminDashboard());
      } else {
        Provider.of<NotificationsProvider>(context, listen: false)
            .getUnreadNotificationsCount();
        navigateAndFinish(VendorDashboardScreen());
      }

      // Show message after navigation is scheduled
      Future.delayed(const Duration(milliseconds: 300), () {
        final newContext = navigatorKey.currentContext;
        if (newContext != null) {
          showMessage(successMessage);
        }
      });
    });
  }
}
