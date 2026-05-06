
import 'package:flutter/material.dart';
import 'package:shebin_shop/core/methods/status_request.dart';
import 'package:shebin_shop/core/widgets/custom_loading_widget.dart';

import '../styles/app_colors.dart';
import '../styles/app_styles.dart';

Widget handleRequestView({
  required StatusRequest statusRequest,
  required String errorMessage,
  required void Function() refresh,
  required Widget body,
  Widget? errorWidget,
}) {
  if (statusRequest == StatusRequest.loading) {
    return Center(child: CustomLoadingWidget());
  } else if (statusRequest == StatusRequest.failure) {
    return errorWidget ?? _buildErrorView(refresh, errorMessage);
  } else if (statusRequest == StatusRequest.offlineFailure) {
    return _buildNoInternetConnectionView(refresh);
  }else{
    return body;
  }
}

Widget _buildNoInternetConnectionView(void Function()? onPressed) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.signal_wifi_off_rounded,
          size: 80,
          color: AppColors.greyColor,
        ),
        SizedBox(height: 20),
        Text(
          "لا يوجد اتصال بالإنترنت",
          style: AppStyles.black12w500.copyWith(fontSize: 18),
        ),
        SizedBox(height: 10),
        Text(
          "يرجى التحقق من اتصالك بالإنترنت والمحاولة مرة أخرى",
          style: AppStyles.greyText10W500
              .copyWith(fontSize: 14, color: AppColors.secondryClr),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 30),
        ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
          ),
          child: Text(
            "إعادة المحاولة",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    ),
  );
}

Widget _buildErrorView(void Function()? onPressed, String? errorMessage) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 80,
            color: Colors.red,
          ),
          SizedBox(height: 20),
          Text(
            errorMessage ?? "هناك مشكله ما الرجاء المحاولة مرة اخرى",
            style: AppStyles.black12w500.copyWith(fontSize: 18),
          ),
          SizedBox(height: 30),
          ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
            ),
            child: Text(
              "إعادة المحاولة",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    ),
  );
}
