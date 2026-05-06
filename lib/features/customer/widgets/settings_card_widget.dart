// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';

class SettingsCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool? trailling;
  final Color? iconColor;
  final Color? textColor;
  final bool isDestructive;

  const SettingsCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.trailling = true,
    this.iconColor,
    this.textColor,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    // Determine colors based on destructive state
    final Color effectiveIconColor =
        isDestructive ? Colors.white : (iconColor ?? AppColors.primaryColor);

    final Color effectiveIconBg = isDestructive
        ? Colors.redAccent
        : (iconColor?.withOpacity(0.1) ?? AppColors.primarySurface);

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Colors.grey.withOpacity(0.1),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16.r),
          splashColor: (isDestructive ? Colors.red : AppColors.primaryColor)
              .withOpacity(0.05),
          highlightColor: (isDestructive ? Colors.red : AppColors.primaryColor)
              .withOpacity(0.02),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Row(
              children: [
                // Icon Box
                Container(
                  width: 44.w,
                  height: 44.w,
                  decoration: BoxDecoration(
                    color: effectiveIconBg,
                    shape: BoxShape.circle,
                    boxShadow: isDestructive
                        ? [
                            BoxShadow(
                              color: Colors.redAccent.withOpacity(0.3),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            )
                          ]
                        : null,
                  ),
                  child: Icon(
                    icon,
                    color: effectiveIconColor,
                    size: 20.sp,
                  ),
                ),

                SizedBox(width: 16.w),

                // Text Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: isDestructive
                              ? Colors.redAccent
                              : (textColor ?? AppColors.darkText),
                          letterSpacing: 0.3,
                        ),
                      ),
                      if (subtitle != null) ...[
                        SizedBox(height: 4.h),
                        Text(
                          subtitle!,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppColors.greyMedium,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Trailing Arrow
                if (trailling == true)
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16.sp,
                    color: AppColors.lightGrey.withOpacity(0.8),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
