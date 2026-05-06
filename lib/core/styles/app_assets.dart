/// App Assets Manager
/// Centralized management of all static assets (images, icons, animations)
class Assets {
  Assets._();

  // ═══════════════════════════════════════════════════════════════
  // BASE PATHS
  // ═══════════════════════════════════════════════════════════════

  static const String _imagesPath = 'assets/images';
  static const String _iconsPath = 'assets/icons';
  static const String _animationsPath = 'assets/animations';

  // ═══════════════════════════════════════════════════════════════
  // APP BRANDING
  // ═══════════════════════════════════════════════════════════════

  /// Main app logo
  static const String logo = '$_imagesPath/shebin.png';

  /// Arabic app logo "فين وبكام ؟"
  static const String appLogo = '$_imagesPath/shebin.png';

  // ═══════════════════════════════════════════════════════════════
  // USER INTERFACE IMAGES
  // ═══════════════════════════════════════════════════════════════

  /// Default user avatar
  static const String avatar = '$_imagesPath/avatar.png';

  /// Empty state illustration
  static const String emptyBox = '$_imagesPath/empty-box.png';

  /// Fortune wheel game image
  static const String fortuneWheel = '$_imagesPath/fortune-wheel.png';

  // ═══════════════════════════════════════════════════════════════
  // NOTIFICATION ICONS
  // ═══════════════════════════════════════════════════════════════

  /// Read notification indicator
  static const String readNotification = '$_imagesPath/readNotification.svg';

  /// Unread notification indicator
  static const String unReadNotification =
      '$_imagesPath/unReadNotification.svg';

  // ═══════════════════════════════════════════════════════════════
  // PLACEHOLDER IMAGES
  // ═══════════════════════════════════════════════════════════════

  /// Network placeholder for loading images
  static const String networkPlaceholder =
      'https://via.placeholder.com/300x300.png?text=Loading...';

  /// Error placeholder when image fails to load
  static const String errorPlaceholder =
      'https://via.placeholder.com/300x300.png?text=Error';

  // ═══════════════════════════════════════════════════════════════
  // LEGACY SUPPORT (for backward compatibility)
  // ═══════════════════════════════════════════════════════════════

  static const String imagesAvatar = avatar;
  static const String imagesEmptyBox = emptyBox;
  static const String imagesFortuneWheel = fortuneWheel;
  static const String imagesLogo = logo;
  static const String imagesAppLogo = appLogo;
  static const String imagesReadNotification = readNotification;
  static const String imagesUnReadNotification = unReadNotification;
}

/// App Icons - Custom icon paths
class AppIcons {
  AppIcons._();

  // Add custom icon paths here if needed
  // static const String customIcon = 'assets/icons/custom_icon.svg';
}

/// App Animations - Lottie animation paths
class AppAnimations {
  AppAnimations._();

  // Add Lottie animation paths here if needed
  // static const String loadingAnimation = 'assets/animations/loading.json';
  // static const String successAnimation = 'assets/animations/success.json';
  // static const String errorAnimation = 'assets/animations/error.json';
}
