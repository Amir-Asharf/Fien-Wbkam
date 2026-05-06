// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';

/// Professional App Styles - Comprehensive Design System
/// A complete styling toolkit for consistent, premium UI design
class AppStyles {
  AppStyles._();

  // ═══════════════════════════════════════════════════════════════
  // TYPOGRAPHY SCALE - Based on Material Design 3
  // ═══════════════════════════════════════════════════════════════

  // Display Styles (Large Headlines)
  static TextStyle displayLarge = TextStyle(
    fontSize: 32.sp,
    fontWeight: FontWeight.w800,
    color: AppColors.darkText,
    letterSpacing: -0.5,
    height: 1.2,
  );

  static TextStyle displayMedium = TextStyle(
    fontSize: 28.sp,
    fontWeight: FontWeight.w700,
    color: AppColors.darkText,
    letterSpacing: -0.25,
    height: 1.25,
  );

  static TextStyle displaySmall = TextStyle(
    fontSize: 24.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.darkText,
    height: 1.3,
  );

  // Headline Styles
  static TextStyle headlineLarge = TextStyle(
    fontSize: 22.sp,
    fontWeight: FontWeight.w700,
    color: AppColors.darkText,
    height: 1.3,
  );

  static TextStyle headlineMedium = TextStyle(
    fontSize: 20.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.darkText,
    height: 1.35,
  );

  static TextStyle headlineSmall = TextStyle(
    fontSize: 18.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.darkText,
    height: 1.4,
  );

  // Title Styles
  static TextStyle titleLarge = TextStyle(
    fontSize: 16.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.darkText,
    height: 1.4,
  );

  static TextStyle titleMedium = TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.darkText,
    height: 1.45,
  );

  static TextStyle titleSmall = TextStyle(
    fontSize: 13.sp,
    fontWeight: FontWeight.w500,
    color: AppColors.darkText,
    height: 1.5,
  );

  // Body Styles
  static TextStyle bodyLarge = TextStyle(
    fontSize: 16.sp,
    fontWeight: FontWeight.w400,
    color: AppColors.darkText,
    height: 1.5,
  );

  static TextStyle bodyMedium = TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w400,
    color: AppColors.darkText,
    height: 1.5,
  );

  static TextStyle bodySmall = TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.w400,
    color: AppColors.greyMedium,
    height: 1.5,
  );

  // Label Styles
  static TextStyle labelLarge = TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
    color: AppColors.darkText,
    height: 1.4,
  );

  static TextStyle labelMedium = TextStyle(
    fontSize: 12.sp,
    fontWeight: FontWeight.w500,
    color: AppColors.greyMedium,
    height: 1.4,
  );

  static TextStyle labelSmall = TextStyle(
    fontSize: 11.sp,
    fontWeight: FontWeight.w500,
    color: AppColors.mutedColor,
    height: 1.4,
  );

  // ═══════════════════════════════════════════════════════════════
  // BLACK TEXT STYLES (Legacy Support)
  // ═══════════════════════════════════════════════════════════════

  static TextStyle black8W300 = const TextStyle(
    fontSize: 8,
    fontWeight: FontWeight.w300,
    color: AppColors.blackColor,
  );

  static TextStyle black10w500 = const TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: AppColors.blackColor,
  );

  static TextStyle black10w700 = const TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    color: AppColors.blackColor,
  );

  static TextStyle black12w400 = const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.blackColor,
  );

  static TextStyle black12w500 = const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.blackColor,
  );

  static TextStyle black12w600 = const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.blackColor,
  );

  static TextStyle black14W400 = const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.blackColor,
  );

  static TextStyle black14W600 = const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.blackColor,
  );

  static TextStyle black14W700 = const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.blackColor,
  );

  static TextStyle black16W500 = const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.blackColor,
  );

  static TextStyle black16W600 = const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.blackColor,
  );

  static TextStyle black16W700 = const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.blackColor,
  );

  static TextStyle black20W400 = const TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w400,
    color: AppColors.blackColor,
  );

  static TextStyle black20W600 = const TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.blackColor,
  );

  // ═══════════════════════════════════════════════════════════════
  // PRIMARY (SLATE) TEXT STYLES
  // ═══════════════════════════════════════════════════════════════

  static TextStyle primary10W500 = const TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: AppColors.primaryColor,
  );

  static TextStyle primary12W500 = const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.primaryColor,
  );

  static TextStyle primary14W400 = const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.primaryColor,
  );

  static TextStyle primary14W600 = const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.primaryColor,
  );

  static TextStyle primary16W500 = const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.primaryColor,
  );

  static TextStyle primary16W700 = const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.primaryColor,
  );

  static TextStyle primary18W700 = const TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.primaryColor,
  );

  static TextStyle primary20W700 = const TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.primaryColor,
  );

  // ═══════════════════════════════════════════════════════════════
  // SECONDARY (TEAL/CYAN) TEXT STYLES
  // ═══════════════════════════════════════════════════════════════

  static TextStyle secondry10w500 = const TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: AppColors.secondryClr,
  );

  static TextStyle secondry12W700 = const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: AppColors.secondryClr,
  );

  static TextStyle secondry14W400 = const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.secondryClr,
  );

  static TextStyle secondry14W700 = const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.secondryClr,
  );

  static TextStyle secondry26W800 = const TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: AppColors.secondryClr,
  );

  // ═══════════════════════════════════════════════════════════════
  // WHITE TEXT STYLES
  // ═══════════════════════════════════════════════════════════════

  static TextStyle white10w500 = const TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: AppColors.whiteColor,
  );

  static TextStyle white12W400 = const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.whiteColor,
  );

  static TextStyle white12w500 = const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.whiteColor,
  );

  static TextStyle white14W500 = const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.whiteColor,
  );

  static TextStyle white14W600 = const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.whiteColor,
  );

  static TextStyle white16W700 = const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.whiteColor,
  );

  static TextStyle white20W500 = const TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w500,
    color: AppColors.whiteColor,
  );

  // ═══════════════════════════════════════════════════════════════
  // GREY TEXT STYLES
  // ═══════════════════════════════════════════════════════════════

  static TextStyle grey10W400 = const TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w400,
    color: AppColors.greyColor,
  );

  static TextStyle grey10W500 = const TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: AppColors.greyColor,
  );

  static TextStyle grey12W400 = const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.greyColor,
  );

  static TextStyle grey14W500 = const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.greyColor,
  );

  static TextStyle greyText10W500 = const TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: AppColors.greyText,
  );

  // ═══════════════════════════════════════════════════════════════
  // STATUS TEXT STYLES
  // ═══════════════════════════════════════════════════════════════

  static TextStyle red14W500 = const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.redColor,
  );

  static TextStyle success14W500 = const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.successColor,
  );

  // ═══════════════════════════════════════════════════════════════
  // CARD DECORATIONS
  // ═══════════════════════════════════════════════════════════════

  /// Standard card decoration with subtle shadow
  static BoxDecoration get cardDecoration => BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      );

  /// Elevated card with stronger shadow
  static BoxDecoration get elevatedCardDecoration => BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      );

  /// Glassmorphism card decoration
  static BoxDecoration get glassCardDecoration => BoxDecoration(
        color: AppColors.whiteColor.withOpacity(0.8),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: AppColors.whiteColor.withOpacity(0.5),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      );

  /// Primary gradient card decoration
  static BoxDecoration get gradientCardDecoration => BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryShadow,
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      );

  /// Gold gradient card for premium features
  static BoxDecoration get goldCardDecoration => BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      );

  /// Dark navy card decoration
  static BoxDecoration get darkCardDecoration => BoxDecoration(
        gradient: AppColors.darkGradient,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondryClr.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      );

  // ═══════════════════════════════════════════════════════════════
  // BUTTON DECORATIONS
  // ═══════════════════════════════════════════════════════════════

  /// Primary button decoration
  static BoxDecoration get primaryButtonDecoration => BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryShadow,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      );

  /// Gold button decoration
  static BoxDecoration get goldButtonDecoration => BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      );

  /// Outlined button decoration
  static BoxDecoration get outlinedButtonDecoration => BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: AppColors.primaryColor,
          width: 2,
        ),
      );

  /// Secondary button decoration
  static BoxDecoration get secondaryButtonDecoration => BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: AppColors.primaryColor.withOpacity(0.3),
          width: 1.5,
        ),
      );

  // ═══════════════════════════════════════════════════════════════
  // CONTAINER DECORATIONS
  // ═══════════════════════════════════════════════════════════════

  /// Outlined container decoration
  static BoxDecoration get outlinedDecoration => BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: AppColors.borderColor,
          width: 1,
        ),
      );

  /// Circular icon container
  static BoxDecoration circularIconDecoration({Color? color}) => BoxDecoration(
        color: color ?? AppColors.primarySurface,
        shape: BoxShape.circle,
      );

  /// Rounded icon container
  static BoxDecoration roundedIconDecoration({Color? color}) => BoxDecoration(
        color: color ?? AppColors.primarySurface,
        borderRadius: BorderRadius.circular(12.r),
      );

  /// Badge decoration
  static BoxDecoration get badgeDecoration => BoxDecoration(
        color: AppColors.accentRose,
        borderRadius: BorderRadius.circular(10.r),
      );

  /// Success badge decoration
  static BoxDecoration get successBadgeDecoration => BoxDecoration(
        color: AppColors.successColor,
        borderRadius: BorderRadius.circular(10.r),
      );

  // ═══════════════════════════════════════════════════════════════
  // INPUT DECORATIONS
  // ═══════════════════════════════════════════════════════════════

  // Standard input field decoration
  static InputDecoration inputDecoration({
    required String hint,
    IconData? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppStyles.grey14W500,
      prefixIcon: prefixIcon != null
          ? Icon(
              prefixIcon,
              color: AppColors.greyColor,
              size: 20.sp,
            )
          : null,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.lightWhite,
      contentPadding: EdgeInsets.symmetric(
        horizontal: 16.w,
        vertical: 14.h,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(
          color: AppColors.borderColor,
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(
          color: AppColors.primaryColor,
          width: 2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(
          color: AppColors.redColor,
          width: 1,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(
          color: AppColors.redColor,
          width: 2,
        ),
      ),
    );
  }

  // Search input decoration
  static InputDecoration searchInputDecoration({
    String hint = 'ابحث هنا...',
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppStyles.grey14W500,
      prefixIcon: Icon(
        Icons.search_rounded,
        color: AppColors.greyMedium,
        size: 22.sp,
      ),
      filled: true,
      fillColor: AppColors.backgroundColor,
      contentPadding: EdgeInsets.symmetric(
        horizontal: 20.w,
        vertical: 16.h,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16.r),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16.r),
        borderSide: BorderSide(
          color: AppColors.borderColor.withOpacity(0.5),
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16.r),
        borderSide: const BorderSide(
          color: AppColors.primaryColor,
          width: 2,
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // SHADOWS
  // ═══════════════════════════════════════════════════════════════

  static List<BoxShadow> get lightShadow => [
        BoxShadow(
          color: AppColors.cardShadow,
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get mediumShadow => [
        BoxShadow(
          color: AppColors.cardShadow,
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];

  static List<BoxShadow> get heavyShadow => [
        BoxShadow(
          color: AppColors.strongShadow,
          blurRadius: 24,
          offset: const Offset(0, 12),
        ),
      ];

  static List<BoxShadow> get primaryGlow => [
        BoxShadow(
          color: AppColors.primaryColor.withOpacity(0.3),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];

  // ═══════════════════════════════════════════════════════════════
  // UTILITY METHODS
  // ═══════════════════════════════════════════════════════════════

  /// Get responsive font size
  static double responsiveFontSize(double size) => size.sp;

  /// Get responsive spacing
  static double responsiveSpacing(double size) => size.w;
}
