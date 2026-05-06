import 'package:flutter/material.dart';

/// ═══════════════════════════════════════════════════════════════
/// RUST & COFFEE THEME - Bold, Warm & Industrial Color Palette
/// Primary: #cd3f24 (Rust Orange) | Contrast: #241d1d (Dark Coffee)
/// ═══════════════════════════════════════════════════════════════

class AppColors {
  AppColors._();

  // ═══════════════════════════════════════════════════════════════
  // PRIMARY COLORS - Rust Orange Brand
  // ═══════════════════════════════════════════════════════════════

  /// Main primary rust - Energetic and bold (#cd3f24)
  static const Color primaryColor = Color.fromARGB(255, 212, 94, 10);

  /// Darker shade for depth and contrast
  static const Color primaryDark = Color(0xFFA0301B);

  /// Lighter shade for highlights
  static const Color primaryLight = Color.fromARGB(255, 233, 50, 14);

  /// Very light rust tint for backgrounds
  static const Color primarySurface = Color(0xFFFFF5F3);

  // ═══════════════════════════════════════════════════════════════
  // SECONDARY / ACCENT COLORS
  // ═══════════════════════════════════════════════════════════════

  /// Dark Coffee - Provides strong contrast (#241d1d)
  static const Color secondryClr = Color(0xFF241D1D);

  /// Accent Teal for complimentary pop
  static const Color accentTeal = Color(0xFF00796B);

  /// Accent Gold for premium features
  static const Color accentGold = Color(0xFFFFC107);

  /// Royal Purple for depth
  static const Color accentViolet = Color(0xFF5E35B1);

  /// Deep Rose for alerts
  static const Color accentRose = Color(0xFFD32F2F);

  // ═══════════════════════════════════════════════════════════════
  // STATUS COLORS
  // ═══════════════════════════════════════════════════════════════

  static const Color successColor = Color(0xFF388E3C);
  static const Color darkGreen = Color(0xFF1B5E20);

  static const Color redColor = Color(0xFFD32F2F);
  static const Color errorColor = Color(0xFFC62828);

  static const Color warningColor = Color(0xFFFFA000);

  static const Color infoColor = Color(0xFF1976D2);

  // ═══════════════════════════════════════════════════════════════
  // NEUTRAL COLORS
  // ═══════════════════════════════════════════════════════════════

  static const Color whiteColor = Color(0xFFFFFFFF);
  static const Color lightWhite = Color(0xFFFAFAFA);
  static const Color backgroundColor = Color(0xFFF9F9F9);

  /// Dark Coffee used as main black/dark text
  static const Color blackColor = Color(0xFF241D1D);
  static const Color darkText = Color(0xFF241D1D);

  // ═══════════════════════════════════════════════════════════════
  // GREY SCALE
  // ═══════════════════════════════════════════════════════════════

  static const Color greyColor = Color(0xFF5D4037); // Warm brown-grey
  static const Color greyMedium = Color(0xFF8D6E63);
  static const Color lightGrey = Color(0xFFD7CCC8);
  static const Color greyText = Color(0xFFA1887F);
  static const Color borderColor = Color(0xFFEFEBE9);
  static const Color mutedColor = Color(0xFFBCAAA4);

  // ═══════════════════════════════════════════════════════════════
  // GRADIENTS
  // ═══════════════════════════════════════════════════════════════

  /// Primary Rust Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFCD3F24),
      Color(0xFFE64A19),
    ],
  );

  /// Deep Rust Gradient
  static const LinearGradient deepOrangeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFA0301B),
      Color(0xFFCD3F24),
    ],
  );

  /// Dark Coffee Gradient
  static const LinearGradient darkGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF1B1616),
      Color(0xFF241D1D),
    ],
  );

  /// Sunset Gradient (Rust to Gold)
  static const LinearGradient sunsetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFCD3F24),
      Color(0xFFFFC107),
    ],
  );

  /// Fire Gradient (Adapting to Rust theme)
  static const LinearGradient fireGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFD32F2F),
      Color(0xFFCD3F24),
      Color(0xFFFFC107),
    ],
  );

  /// Card Gradient
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFFFFFFF),
      Color(0xFFFAFAFA),
    ],
  );

  /// Ocean Gradient (Teal contrast)
  static const LinearGradient oceanGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF00695C),
      Color(0xFF00897B),
    ],
  );

  /// Gold Gradient
  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFFA000),
      Color(0xFFFFC107),
    ],
  );

  /// Success Gradient
  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF2E7D32),
      Color(0xFF43A047),
    ],
  );

  /// Glass/Frost Gradient
  static const LinearGradient glassGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0x99FFFFFF),
      Color(0x4DFFFFFF),
    ],
  );

  /// Purple Gradient
  static const LinearGradient purpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF4527A0),
      Color(0xFF5E35B1),
    ],
  );

  // ═══════════════════════════════════════════════════════════════
  // SHADOWS
  // ═══════════════════════════════════════════════════════════════

  static Color primaryShadow = const Color(0xFFCD3F24).withOpacity(0.35);
  static Color cardShadow = const Color(0xFF241D1D).withOpacity(0.08);
  static Color strongShadow = const Color(0xFF241D1D).withOpacity(0.16);
  static Color softShadow = const Color(0xFF5D4037).withOpacity(0.12);
  static Color orangeShadow = const Color(0xFFCD3F24).withOpacity(0.25);

  // ═══════════════════════════════════════════════════════════════
  // OVERLAYS
  // ═══════════════════════════════════════════════════════════════

  static Color darkOverlay = const Color(0xFF241D1D).withOpacity(0.5);
  static Color lightOverlay = const Color(0xFFFFFFFF).withOpacity(0.1);
  static Color orangeOverlay = const Color(0xFFCD3F24).withOpacity(0.1);

  // ═══════════════════════════════════════════════════════════════
  // SPECIAL COLORS
  // ═══════════════════════════════════════════════════════════════

  /// Badge colors
  static const Color badgeNew = Color(0xFFCD3F24);
  static const Color badgeSale = Color(0xFFD32F2F);
  static const Color badgeHot = Color(0xFFFFCA28);

  /// Rating star color
  static const Color starColor = Color(0xFFFFC107);

  /// Divider color
  static const Color dividerColor = Color(0xFFEFEBE9);
}
