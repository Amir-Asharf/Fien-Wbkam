
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../styles/app_colors.dart';
import '../styles/app_styles.dart';

class MainButton extends StatelessWidget {
  const MainButton({
    super.key,
    this.width = double.infinity,
    required this.title,
    this.onPressed,
    this.backgroundColor,
    this.textColor,
  });
  final double? width;
  final String title;
  final void Function()? onPressed;
  final Color? backgroundColor;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? AppColors.primaryColor,
          padding: EdgeInsets.symmetric(
            vertical: 16.h,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          title,
          style: AppStyles.white14W600.copyWith(color: textColor),
        ),
      ),
    );
  }
}

class MainOutlineButton extends StatelessWidget {
  const MainOutlineButton(
      {super.key,
      this.width = double.infinity,
      required this.title,
      this.onPressed, this.backgroundColor, this.textColor, this.sideCColor});
  final double? width;
  final String title;
  final void Function()? onPressed;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? sideCColor;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor:backgroundColor ?? AppColors.whiteColor,
          padding: EdgeInsets.symmetric(
            vertical: 16.h,
          ),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: BorderSide(
                color:sideCColor ?? AppColors.primaryColor,
              )),
        ),
        onPressed: onPressed,
        child: Text(
          title,
          style: AppStyles.black16W500.copyWith(
            color: textColor
          ),
        ),
      ),
    );
  }
}
