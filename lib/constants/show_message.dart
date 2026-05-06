import 'package:flutter/material.dart';
import 'package:shebin_shop/main.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';

// -----------------------------------------------------------------------------
// PREMIUM TOAST / SNACKBAR SYSTEM
// -----------------------------------------------------------------------------

void showMessage(String message) {
  _showCustomSnackBar(
    message: message,
    backgroundColor: AppColors.primaryColor,
    icon: Icons.info_outline_rounded,
  );
}

void showSuccessMessage(String message) {
  _showCustomSnackBar(
    message: message,
    backgroundColor: const Color(0xFF2E7D32), // Deep Green
    icon: Icons.check_circle_outline_rounded,
    isGradient: true,
    gradientColors: [const Color(0xFF43A047), const Color(0xFF2E7D32)],
  );
}

void showErrorToast(String message) {
  _showCustomSnackBar(
    message: message,
    backgroundColor: const Color(0xFFC62828), // Deep Red
    icon: Icons.error_outline_rounded,
    isGradient: true,
    gradientColors: [const Color(0xFFEF5350), const Color(0xFFC62828)],
  );
}

void _showCustomSnackBar({
  required String message,
  required Color backgroundColor,
  required IconData icon,
  bool isGradient = false,
  List<Color>? gradientColors,
}) {
  final context = navigatorKey.currentContext;
  if (context == null) return;

  ScaffoldMessenger.of(context).removeCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 4),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      content: Stack(
        clipBehavior: Clip.none,
        children: [
          // Main Container
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isGradient ? null : backgroundColor,
              gradient: isGradient
                  ? LinearGradient(
                      colors: gradientColors!,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: backgroundColor.withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.15),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                // Icon Bubble
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),

                // Text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        message,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Decorative Circle (Top Right)
          Positioned(
            top: -10,
            right: -10,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
