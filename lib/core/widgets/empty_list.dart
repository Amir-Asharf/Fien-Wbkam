import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/core/styles/app_assets.dart';

class EmptyList extends StatelessWidget {
  final String message;
  final String? subMessage;
  final IconData? customIcon;

  const EmptyList({
    super.key,
    required this.message,
    this.subMessage,
    this.customIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 24.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Styled Icon/Image Container
            Container(
              width: 140.w,
              height: 140.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryColor.withValues(alpha: 0.05),
                border: Border.all(
                  color: AppColors.primaryColor.withValues(alpha: 0.1),
                  width: 2,
                ),
              ),
              child: Center(
                child: customIcon != null
                    ? Icon(
                        customIcon,
                        size: 60.sp,
                        color: AppColors.primaryColor.withValues(alpha: 0.6),
                      )
                    : Opacity(
                        opacity: 0.8,
                        child: Image.asset(
                          Assets.imagesEmptyBox,
                          height: 70.h,
                          width: 70.w,
                          color: AppColors.primaryColor.withValues(alpha: 0.6),
                          colorBlendMode: BlendMode.srcIn,
                        ),
                      ),
              ),
            ),

            SizedBox(height: 24.h),

            // Message
            Text(
              message,
              style: TextStyle(
                fontFamily: "Cairo",
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.titleMedium?.color,
                height: 1.3,
              ),
              textAlign: TextAlign.center,
            ),

            if (subMessage != null) ...[
              SizedBox(height: 8.h),
              Text(
                subMessage!,
                style: TextStyle(
                  fontFamily: "Cairo",
                  fontSize: 14.sp,
                  color: Colors.grey[500],
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
