import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';

class CustomDropDown extends StatelessWidget {
  final List<String> cityOptions;
  final String? selectedCity;
  final void Function(String?)? onChanged;
  final Widget? prefixIcon;
  final String? hintText;
  final String? labelText;
  final String? Function(String?)? validator;
  final bool isDense;

  const CustomDropDown({
    super.key,
    required this.cityOptions,
    required this.selectedCity,
    this.onChanged,
    this.prefixIcon,
    this.hintText,
    this.labelText,
    this.validator,
    this.isDense = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        value: (selectedCity == null || selectedCity!.isEmpty)
            ? null
            : selectedCity,
        isDense: isDense,
        icon: Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppColors.greyColor,
          size: 24.sp,
        ),
        style: TextStyle(
          fontFamily: "Cairo",
          fontSize: 14.sp,
          color: AppColors.blackColor,
          fontWeight: FontWeight.w500,
        ),
        dropdownColor: Colors.white,
        menuMaxHeight: 300.h,
        borderRadius: BorderRadius.circular(16.r),
        decoration: InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
          hintText: hintText,
          hintStyle: TextStyle(
            fontFamily: "Cairo",
            fontSize: 12.sp,
            color: Colors.grey[400],
          ),
          labelText: labelText,
          labelStyle: TextStyle(
            fontFamily: "Cairo",
            fontSize: 14.sp,
            color: Colors.grey[600],
          ),
          prefixIcon: prefixIcon,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: BorderSide(
              color: Colors.grey.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: BorderSide(
              color: Colors.grey.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: BorderSide(
              color: AppColors.primaryColor,
              width: 1.5,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: const BorderSide(
              color: Colors.red,
              width: 1,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: const BorderSide(
              color: Colors.red,
              width: 1.5,
            ),
          ),
          fillColor: Colors.white,
          filled: true,
        ),
        items: cityOptions.map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(
              value,
              style: TextStyle(
                fontFamily: "Cairo",
                fontSize: 14.sp,
                color: AppColors.blackColor,
              ),
            ),
          );
        }).toList(),
        onChanged: onChanged,
        validator: validator,
      ),
    );
  }
}
