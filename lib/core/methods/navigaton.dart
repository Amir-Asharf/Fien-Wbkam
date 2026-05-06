import 'package:flutter/material.dart';
import 'package:shebin_shop/main.dart';

/// ═══════════════════════════════════════════════════════════════════════════
/// ENHANCED NAVIGATION UTILITIES
/// Professional page transitions with multiple animation styles
/// ═══════════════════════════════════════════════════════════════════════════

/// Navigation transition types
enum NavTransition {
  /// Slide from right to left (default for RTL apps)
  slideRight,

  /// Slide from left to right
  slideLeft,

  /// Slide from bottom to top
  slideUp,

  /// Slide from top to bottom
  slideDown,

  /// Fade in/out transition
  fade,

  /// Scale with fade effect
  scale,

  /// Scale from center with fade
  scaleCenter,

  /// Rotation with fade
  rotate,

  /// Size transition (grows from center)
  size,

  /// Slide with fade combined
  slideFade,

  /// No animation (instant)
  none,
}

/// ═══════════════════════════════════════════════════════════════════════════
/// MAIN NAVIGATION FUNCTIONS
/// ═══════════════════════════════════════════════════════════════════════════

/// Navigate to a new screen with custom transition
///
/// [widget] - The destination screen widget
/// [transition] - Animation type (default: slideRight for RTL)
/// [duration] - Animation duration in milliseconds
/// [curve] - Animation curve
/// [settings] - Route settings for named routes
void navigateTo(
  Widget widget, {
  NavTransition transition = NavTransition.slideRight,
  int duration = 300,
  Curve curve = Curves.easeInOut,
  RouteSettings? settings,
}) {
  Navigator.push(
    navigatorKey.currentState!.context,
    _buildPageRoute(
      widget: widget,
      transition: transition,
      duration: duration,
      curve: curve,
      settings: settings,
    ),
  );
}

/// Navigate to a new screen and remove all previous routes
///
/// Use for login/logout flows where you want to clear the navigation stack
void navigateAndFinish(
  Widget widget, {
  NavTransition transition = NavTransition.fade,
  int duration = 400,
  Curve curve = Curves.easeInOut,
  RouteSettings? settings,
}) {
  Navigator.pushAndRemoveUntil(
    navigatorKey.currentState!.context,
    _buildPageRoute(
      widget: widget,
      transition: transition,
      duration: duration,
      curve: curve,
      settings: settings,
    ),
    (route) => false,
  );
}

/// Replace current screen with a new one
///
/// Use when you want to replace current screen without adding to stack
void navigateAndReplace(
  Widget widget, {
  NavTransition transition = NavTransition.slideFade,
  int duration = 350,
  Curve curve = Curves.easeInOut,
  RouteSettings? settings,
}) {
  Navigator.pushReplacement(
    navigatorKey.currentState!.context,
    _buildPageRoute(
      widget: widget,
      transition: transition,
      duration: duration,
      curve: curve,
      settings: settings,
    ),
  );
}

/// Navigate with context (useful when navigatorKey is not available)
void navigateWithContext(
  BuildContext context,
  Widget widget, {
  NavTransition transition = NavTransition.slideRight,
  int duration = 300,
  Curve curve = Curves.easeInOut,
  RouteSettings? settings,
}) {
  Navigator.push(
    context,
    _buildPageRoute(
      widget: widget,
      transition: transition,
      duration: duration,
      curve: curve,
      settings: settings,
    ),
  );
}

/// Replace with context
void replaceWithContext(
  BuildContext context,
  Widget widget, {
  NavTransition transition = NavTransition.slideFade,
  int duration = 350,
  Curve curve = Curves.easeInOut,
  RouteSettings? settings,
}) {
  Navigator.pushReplacement(
    context,
    _buildPageRoute(
      widget: widget,
      transition: transition,
      duration: duration,
      curve: curve,
      settings: settings,
    ),
  );
}

/// Pop current screen and return optional result
void navigateBack<T>([T? result]) {
  Navigator.pop(navigatorKey.currentState!.context, result);
}

/// Pop with context
void navigateBackWithContext<T>(BuildContext context, [T? result]) {
  Navigator.pop(context, result);
}

/// Pop until a specific route
void popUntilRoute(String routeName) {
  Navigator.popUntil(
    navigatorKey.currentState!.context,
    ModalRoute.withName(routeName),
  );
}

/// Pop multiple screens
void popMultiple(int count) {
  int popped = 0;
  Navigator.popUntil(navigatorKey.currentState!.context, (route) {
    return popped++ >= count;
  });
}

/// Check if can pop
bool canPop() {
  return Navigator.canPop(navigatorKey.currentState!.context);
}

/// ═══════════════════════════════════════════════════════════════════════════
/// DIALOG & MODAL NAVIGATION
/// ═══════════════════════════════════════════════════════════════════════════

/// Show a modal bottom sheet with custom styling
Future<T?> showStyledBottomSheet<T>(
  BuildContext context, {
  required Widget child,
  bool isDismissible = true,
  bool enableDrag = true,
  bool isScrollControlled = true,
  Color? backgroundColor,
  double? height,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    isScrollControlled: isScrollControlled,
    backgroundColor: Colors.transparent,
    builder: (context) => Container(
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Flexible(child: child),
        ],
      ),
    ),
  );
}

/// Show a custom dialog with animations
Future<T?> showStyledDialog<T>(
  BuildContext context, {
  required Widget child,
  bool barrierDismissible = true,
  Color? barrierColor,
  EdgeInsets? padding,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: '',
    barrierColor: barrierColor ?? Colors.black54,
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, animation, secondaryAnimation) {
      return Center(
        child: Padding(
          padding: padding ?? const EdgeInsets.all(24),
          child: Material(
            color: Colors.transparent,
            child: child,
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curvedAnimation = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
      );
      return ScaleTransition(
        scale: Tween<double>(begin: 0.8, end: 1.0).animate(curvedAnimation),
        child: FadeTransition(
          opacity: animation,
          child: child,
        ),
      );
    },
  );
}

/// ═══════════════════════════════════════════════════════════════════════════
/// PAGE ROUTE BUILDER - Creates custom animated routes
/// ═══════════════════════════════════════════════════════════════════════════

PageRouteBuilder<T> _buildPageRoute<T>({
  required Widget widget,
  required NavTransition transition,
  required int duration,
  required Curve curve,
  RouteSettings? settings,
}) {
  return PageRouteBuilder<T>(
    settings: settings ?? const RouteSettings(),
    transitionDuration: Duration(milliseconds: duration),
    reverseTransitionDuration: Duration(milliseconds: (duration * 0.8).toInt()),
    pageBuilder: (context, animation, secondaryAnimation) => widget,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return _buildTransition(
        animation: animation,
        secondaryAnimation: secondaryAnimation,
        child: child,
        transition: transition,
        curve: curve,
      );
    },
  );
}

Widget _buildTransition({
  required Animation<double> animation,
  required Animation<double> secondaryAnimation,
  required Widget child,
  required NavTransition transition,
  required Curve curve,
}) {
  final curvedAnimation = CurvedAnimation(parent: animation, curve: curve);

  switch (transition) {
    case NavTransition.slideRight:
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1.0, 0.0),
          end: Offset.zero,
        ).animate(curvedAnimation),
        child: child,
      );

    case NavTransition.slideLeft:
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(-1.0, 0.0),
          end: Offset.zero,
        ).animate(curvedAnimation),
        child: child,
      );

    case NavTransition.slideUp:
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.0, 1.0),
          end: Offset.zero,
        ).animate(curvedAnimation),
        child: child,
      );

    case NavTransition.slideDown:
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.0, -1.0),
          end: Offset.zero,
        ).animate(curvedAnimation),
        child: child,
      );

    case NavTransition.fade:
      return FadeTransition(
        opacity: curvedAnimation,
        child: child,
      );

    case NavTransition.scale:
      return ScaleTransition(
        scale: Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
        ),
        child: FadeTransition(
          opacity: curvedAnimation,
          child: child,
        ),
      );

    case NavTransition.scaleCenter:
      return ScaleTransition(
        scale: Tween<double>(begin: 0.5, end: 1.0).animate(curvedAnimation),
        child: FadeTransition(
          opacity: curvedAnimation,
          child: child,
        ),
      );

    case NavTransition.rotate:
      return RotationTransition(
        turns: Tween<double>(begin: 0.5, end: 1.0).animate(curvedAnimation),
        child: FadeTransition(
          opacity: curvedAnimation,
          child: child,
        ),
      );

    case NavTransition.size:
      return Align(
        child: SizeTransition(
          sizeFactor: curvedAnimation,
          child: child,
        ),
      );

    case NavTransition.slideFade:
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.3, 0.0),
          end: Offset.zero,
        ).animate(curvedAnimation),
        child: FadeTransition(
          opacity: curvedAnimation,
          child: child,
        ),
      );

    case NavTransition.none:
      return child;
  }
}

/// ═══════════════════════════════════════════════════════════════════════════
/// HERO NAVIGATION - For shared element transitions
/// ═══════════════════════════════════════════════════════════════════════════

/// Navigate with hero animation support
void navigateWithHero(
  Widget widget, {
  NavTransition transition = NavTransition.fade,
  int duration = 400,
  Curve curve = Curves.easeInOut,
}) {
  navigateTo(
    widget,
    transition: transition,
    duration: duration,
    curve: curve,
  );
}

/// ═══════════════════════════════════════════════════════════════════════════
/// LEGACY SUPPORT - Maintains backward compatibility
/// ═══════════════════════════════════════════════════════════════════════════

/// Legacy replacement navigate (kept for backward compatibility)
@Deprecated('Use navigateAndReplace instead')
void replacementNavigate(BuildContext context, Widget widget) {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => widget),
  );
}
