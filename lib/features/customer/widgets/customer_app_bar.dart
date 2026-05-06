// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconly/iconly.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/constants/cache_helper.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/styles/app_assets.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/features/notifications/notifications_provider.dart';
import 'package:shebin_shop/features/notifications/notifications_screen.dart';
import 'package:shebin_shop/features/customer/screens/cart_screen.dart';
import 'package:shebin_shop/features/wheel/weal_screen.dart';

class CustomerAppBar extends StatelessWidget {
  const CustomerAppBar({super.key, required this.title, this.isHome});
  final String title;
  final bool? isHome;

  // Custom height for the curved app bar
  static final double preferredHeight = 90.h;

  @override
  Widget build(BuildContext context) {
    return Consumer<NotificationsProvider>(builder: (context, value, child) {
      return SizedBox(
        height: preferredHeight,
        child: Stack(
          children: [
            // 1. Background Container
            Container(
              decoration: BoxDecoration(
                color: AppColors.secondryClr, // Matching the Dark Nav Bar
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(30.r),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.secondryClr.withValues(alpha: 0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
            ),

            // 2. Pattern Overlay (Subtle)
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(30.r),
                ),
                child: Opacity(
                  opacity: 0.05,
                  child: Image.asset(
                    Assets.imagesLogo,
                    repeat: ImageRepeat.repeat,
                    color: Colors.white,
                    errorBuilder: (_, __, ___) => const SizedBox(),
                  ),
                ),
              ),
            ),

            // 3. Content
            SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                child: Row(
                  children: [
                    // Title/Back
                    Expanded(
                      child: Row(
                        children: [
                          if (isHome != true) _buildBackButton(context),
                          if (isHome != true) horizontalSpace(12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  title,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (isHome == true)
                                  Text(
                                    'مرحباً بك مجدداً 👋',
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.7),
                                      fontSize: 12.sp,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Actions
                    if (isHome != false)
                      Row(
                        children: [
                          // Fortune Wheel
                          if (CacheHelper().getData(key: "TOKEN") != null)
                            _buildModernActionBtn(
                              onTap: () => navigateTo(LuckWheel()),
                              icon: SizedBox(
                                width: 22.w,
                                height: 22.w,
                                child: Image.asset(Assets.imagesFortuneWheel),
                              ),
                              tooltip: "عجلة الحظ",
                              isSpecial: true,
                            ),

                          horizontalSpace(8),

                          // Notifications
                          _buildModernActionBtn(
                            onTap: () => navigateTo(NotificationsScreen()),
                            icon: Icon(IconlyBold.notification,
                                color: Colors.white, size: 24.sp),
                            badgeCount: value.unreadNotificationsCount,
                            tooltip: "الإشعارات",
                          ),

                          horizontalSpace(8),

                          // Cart
                          _buildModernActionBtn(
                            onTap: () => navigateTo(CartScreen()),
                            icon: Icon(IconlyBold.buy,
                                color: Colors.white, size: 24.sp),
                            badgeCount: value.basketCount,
                            tooltip: "السلة",
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildBackButton(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: () => Navigator.pop(context),
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.all(10.w),
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 20.sp,
          ),
        ),
      ),
    );
  }

  Widget _buildModernActionBtn({
    required VoidCallback onTap,
    required Widget icon,
    int badgeCount = 0,
    String? tooltip,
    bool isSpecial = false,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Button
        Material(
          color: isSpecial
              ? AppColors.primaryColor.withValues(alpha: 0.2)
              : Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16.r),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16.r),
            splashColor: AppColors.primaryColor.withValues(alpha: 0.2),
            child: Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: isSpecial
                      ? AppColors.primaryColor.withValues(alpha: 0.5)
                      : Colors.white.withValues(alpha: 0.1),
                  width: 1,
                ),
              ),
              child: Center(child: icon),
            ),
          ),
        ),

        // Modern Badge
        if (badgeCount > 0)
          Positioned(
            top: -2,
            right: -2,
            child: Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: AppColors.primaryColor, // Matching Rust theme
                shape: BoxShape.circle,
                border: Border.all(
                    color: AppColors.secondryClr, width: 2), // Ring to match bg
              ),
              constraints: BoxConstraints(
                minWidth: 20.w,
                minHeight: 20.w,
              ),
              child: Center(
                child: Text(
                  badgeCount > 99 ? '99+' : badgeCount.toString(),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
