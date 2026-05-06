
import 'package:flutter/material.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/core/styles/app_styles.dart';

class CustomErrorWidget extends StatelessWidget {
  const CustomErrorWidget({super.key, this.onPressed, this.errorMessage});
  final void Function()? onPressed;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    return Center(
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
  );
  }
}