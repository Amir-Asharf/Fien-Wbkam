import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';

/// ═══════════════════════════════════════════════════════════════
/// CUSTOM APP BAR - Modern & Premium Design
/// ═══════════════════════════════════════════════════════════════

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.showBackButton = true,
    this.centerTitle = true,
    this.elevation = 0,
    this.backgroundColor,
    this.textColor,
    this.iconColor,
    this.useGradient = false,
    this.gradientColors,
    this.titleWidget,
    this.bottomWidget,
    this.flexibleSpace,
    this.systemOverlayStyle,
  });

  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBackButton;
  final bool centerTitle;
  final double elevation;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? iconColor;
  final bool useGradient;
  final List<Color>? gradientColors;
  final Widget? titleWidget;
  final PreferredSizeWidget? bottomWidget;
  final Widget? flexibleSpace;
  final SystemUiOverlayStyle? systemOverlayStyle;

  @override
  Size get preferredSize => Size.fromHeight(
      kToolbarHeight + (bottomWidget?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();

    // Determine colors based on gradient or solid
    final bgColor = backgroundColor ?? AppColors.whiteColor;
    final txtColor =
        textColor ?? (useGradient ? Colors.white : AppColors.darkText);
    final icnColor =
        iconColor ?? (useGradient ? Colors.white : AppColors.darkText);

    // System overlay style
    final overlayStyle = systemOverlayStyle ??
        (useGradient ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark);

    return Container(
      decoration: useGradient
          ? BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors ??
                    [
                      AppColors.primaryDark,
                      AppColors.primaryColor,
                      AppColors.primaryLight,
                    ],
              ),
              boxShadow: elevation > 0
                  ? [
                      BoxShadow(
                        color: AppColors.primaryColor.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            )
          : BoxDecoration(
              color: bgColor,
              boxShadow: elevation > 0
                  ? [
                      BoxShadow(
                        color: AppColors.cardShadow,
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
      child: AppBar(
        systemOverlayStyle: overlayStyle,
        title: titleWidget ??
            Text(
              title,
              style: TextStyle(
                color: txtColor,
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
        centerTitle: centerTitle,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        leading: leading ??
            (showBackButton && canPop
                ? _buildBackButton(context, icnColor, useGradient)
                : null),
        leadingWidth: 60.w,
        actions: actions != null
            ? [
                ...actions!,
                SizedBox(width: 8.w),
              ]
            : null,
        iconTheme: IconThemeData(color: icnColor),
        bottom: bottomWidget,
        flexibleSpace: flexibleSpace,
      ),
    );
  }

  Widget _buildBackButton(BuildContext context, Color color, bool isGradient) {
    return Padding(
      padding: EdgeInsets.only(left: 8.w, right: 8.w),
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => Navigator.of(context).pop(),
            borderRadius: BorderRadius.circular(12.r),
            splashColor: isGradient
                ? Colors.white.withOpacity(0.2)
                : AppColors.primaryColor.withOpacity(0.1),
            highlightColor: isGradient
                ? Colors.white.withOpacity(0.1)
                : AppColors.primaryColor.withOpacity(0.05),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: isGradient
                    ? Colors.white.withOpacity(0.15)
                    : AppColors.backgroundColor,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: isGradient
                      ? Colors.white.withOpacity(0.2)
                      : AppColors.lightGrey.withOpacity(0.5),
                  width: 1,
                ),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: color,
                size: 18.sp,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ═══════════════════════════════════════════════════════════════
/// APP BAR ACTION BUTTON - Premium Style with Badge Support
/// ═══════════════════════════════════════════════════════════════

class AppBarActionButton extends StatelessWidget {
  const AppBarActionButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.badgeCount,
    this.color,
    this.backgroundColor,
    this.size,
    this.isOnGradient = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final int? badgeCount;
  final Color? color;
  final Color? backgroundColor;
  final double? size;
  final bool isOnGradient;

  @override
  Widget build(BuildContext context) {
    final defaultColor = isOnGradient ? Colors.white : AppColors.darkText;
    final defaultBgColor = isOnGradient
        ? Colors.white.withOpacity(0.15)
        : AppColors.backgroundColor;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12.r),
              splashColor: isOnGradient
                  ? Colors.white.withOpacity(0.2)
                  : AppColors.primaryColor.withOpacity(0.1),
              child: Container(
                width: size ?? 40.w,
                height: size ?? 40.w,
                decoration: BoxDecoration(
                  color: backgroundColor ?? defaultBgColor,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: isOnGradient
                        ? Colors.white.withOpacity(0.2)
                        : AppColors.lightGrey.withOpacity(0.5),
                    width: 1,
                  ),
                ),
                child: Icon(
                  icon,
                  color: color ?? defaultColor,
                  size: 20.sp,
                ),
              ),
            ),
          ),
          if (badgeCount != null && badgeCount! > 0)
            Positioned(
              top: -4,
              right: -4,
              child: Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  gradient: AppColors.sunsetGradient,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isOnGradient
                        ? AppColors.primaryDark
                        : AppColors.whiteColor,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentRose.withOpacity(0.4),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                constraints: BoxConstraints(
                  minWidth: 18.w,
                  minHeight: 18.w,
                ),
                child: Center(
                  child: Text(
                    badgeCount! > 99 ? '99+' : badgeCount.toString(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9.sp,
                      fontWeight: FontWeight.bold,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// ═══════════════════════════════════════════════════════════════
/// SLIVER APP BAR DELEGATE - For Custom Height App Bars
/// ═══════════════════════════════════════════════════════════════

class SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  SliverAppBarDelegate({
    required this.minHeight,
    required this.maxHeight,
    required this.child,
  });

  final double minHeight;
  final double maxHeight;
  final Widget child;

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox.expand(child: child);
  }

  @override
  bool shouldRebuild(SliverAppBarDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}

/// ═══════════════════════════════════════════════════════════════
/// SEARCH APP BAR - Modern Search Bar Style
/// ═══════════════════════════════════════════════════════════════

class SearchAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SearchAppBar({
    super.key,
    required this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.controller,
    this.showBackButton = true,
    this.actions,
    this.autofocus = false,
  });

  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextEditingController? controller;
  final bool showBackButton;
  final List<Widget>? actions;
  final bool autofocus;

  @override
  Size get preferredSize => Size.fromHeight(70.h);

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();

    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8.h,
        left: 16.w,
        right: 16.w,
        bottom: 8.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Back Button
          if (showBackButton && canPop)
            Padding(
              padding: EdgeInsets.only(right: 12.w),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  borderRadius: BorderRadius.circular(12.r),
                  child: Container(
                    width: 44.w,
                    height: 44.w,
                    decoration: BoxDecoration(
                      color: AppColors.backgroundColor,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: AppColors.lightGrey.withOpacity(0.5),
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: AppColors.darkText,
                      size: 18.sp,
                    ),
                  ),
                ),
              ),
            ),

          // Search Field
          Expanded(
            child: Container(
              height: 48.h,
              decoration: BoxDecoration(
                color: AppColors.backgroundColor,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: AppColors.lightGrey.withOpacity(0.5),
                  width: 1,
                ),
              ),
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                onSubmitted: onSubmitted,
                autofocus: autofocus,
                textInputAction: TextInputAction.search,
                style: TextStyle(
                  fontSize: 15.sp,
                  color: AppColors.darkText,
                ),
                decoration: InputDecoration(
                  hintText: hintText,
                  hintStyle: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.greyMedium,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: AppColors.greyMedium,
                    size: 22.sp,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 14.h,
                  ),
                ),
              ),
            ),
          ),

          // Actions
          if (actions != null) ...actions!,
        ],
      ),
    );
  }
}
