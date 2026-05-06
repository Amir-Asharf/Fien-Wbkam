import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'package:shebin_shop/constants/cache_helper.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/features/customer/screens/customer_nav_bar.dart';
import 'package:shebin_shop/features/onboarding/screens/onboarding_screen.dart';
import 'package:shebin_shop/features/super_admin/screens/super_admin_dashboard.dart';
import 'package:shebin_shop/features/vendor/screens/vendor_dashboard_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Animation Controllers
  late AnimationController _logoController;
  late AnimationController _pulseController;
  late AnimationController _textController;
  late AnimationController _particleController;
  late AnimationController _progressController;
  late AnimationController _shimmerController;
  late AnimationController _ringController;

  // Animations
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoRotateAnimation;
  late Animation<double> _logoOpacityAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _textSlideAnimation;
  late Animation<double> _textOpacityAnimation;
  late Animation<double> _taglineAnimation;
  late Animation<double> _progressAnimation;
  late Animation<double> _shimmerAnimation;
  late Animation<double> _ringAnimation;

  // Responsive helpers
  late double _screenWidth;
  late double _screenHeight;
  late double _logoSize;
  late double _titleSize;
  late double _subtitleSize;
  late double _progressWidth;
  late bool _isSmallScreen;
  late bool _isTablet;

  @override
  void initState() {
    super.initState();
    // Set system UI for immersive experience
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFF1B1616),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
    _initAnimations();
    _startAnimationSequence();
  }

  void _initAnimations() {
    // Logo Animation Controller
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    );

    // Pulse Animation for glow effect
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Text Animation Controller
    _textController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    // Particle/Background Animation
    _particleController = AnimationController(
      duration: const Duration(milliseconds: 4000),
      vsync: this,
    );

    // Progress Bar Animation
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );

    // Shimmer Animation
    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    // Ring Animation
    _ringController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );

    // Logo Animations with bounce effect
    _logoScaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.15)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.15, end: 0.95)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.95, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 30,
      ),
    ]).animate(_logoController);

    _logoRotateAnimation = Tween<double>(
      begin: -0.15,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0.0, 0.7, curve: Curves.elasticOut),
    ));

    _logoOpacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0.0, 0.4, curve: Curves.easeIn),
    ));

    // Pulse Animation
    _pulseAnimation = Tween<double>(
      begin: 0.95,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    // Text Animations
    _textSlideAnimation = Tween<double>(
      begin: 50.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _textController,
      curve: Curves.easeOutCubic,
    ));

    _textOpacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _textController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
    ));

    _taglineAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _textController,
      curve: const Interval(0.4, 1.0, curve: Curves.easeIn),
    ));

    // Progress Animation
    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    ));

    // Shimmer Animation
    _shimmerAnimation = Tween<double>(
      begin: -1.0,
      end: 2.0,
    ).animate(CurvedAnimation(
      parent: _shimmerController,
      curve: Curves.easeInOut,
    ));

    // Ring Animation
    _ringAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _ringController,
      curve: Curves.easeOut,
    ));
  }

  void _startAnimationSequence() async {
    // Start logo animation
    _logoController.forward();

    // Start particle animation
    _particleController.repeat();

    // Start ring animation
    await Future.delayed(const Duration(milliseconds: 300));
    _ringController.forward();

    // Wait a bit then start text animation
    await Future.delayed(const Duration(milliseconds: 600));
    _textController.forward();

    // Start pulse animation (loop)
    _pulseController.repeat(reverse: true);

    // Start shimmer animation (loop)
    _shimmerController.repeat();

    // Start progress bar
    await Future.delayed(const Duration(milliseconds: 300));

    // Add listener to navigate when progress reaches 100%
    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        // Small delay after 100% for visual feedback
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) {
            _navigateToHome();
          }
        });
      }
    });

    _progressController.forward();
  }

  void _navigateToHome() {
    // Mark splash as shown
    CacheHelper().saveData(key: 'splashShown', value: true);

    // Check if onboarding was shown
    final onboardingShown =
        CacheHelper().getData(key: 'onboardingShown') ?? false;

    Widget nextScreen;

    if (!onboardingShown) {
      // First time - go to onboarding
      nextScreen = const OnboardingScreen();
    } else {
      // Onboarding done - navigate based on user role
      final role = CacheHelper().getData(key: "role");

      if (role == "SuperAdmin") {
        nextScreen = SuperAdminDashboard();
      } else if (role == "Admin") {
        nextScreen = VendorDashboardScreen();
      } else {
        nextScreen = MainScreen();
      }
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => nextScreen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            ),
            child: ScaleTransition(
              scale: Tween<double>(begin: 1.05, end: 1.0).animate(
                CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOut,
                ),
              ),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  void _calculateResponsiveSizes(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    _screenWidth = mediaQuery.size.width;
    _screenHeight = mediaQuery.size.height;

    // Determine device type
    _isSmallScreen = _screenWidth < 360;
    _isTablet = _screenWidth >= 600;

    // Calculate responsive sizes
    if (_isTablet) {
      _logoSize = _screenWidth * 0.25;
      _titleSize = _screenWidth * 0.07;
      _subtitleSize = _screenWidth * 0.035;
      _progressWidth = _screenWidth * 0.4;
    } else if (_isSmallScreen) {
      _logoSize = _screenWidth * 0.35;
      _titleSize = _screenWidth * 0.085;
      _subtitleSize = _screenWidth * 0.04;
      _progressWidth = _screenWidth * 0.55;
    } else {
      _logoSize = _screenWidth * 0.38;
      _titleSize = _screenWidth * 0.09;
      _subtitleSize = _screenWidth * 0.042;
      _progressWidth = _screenWidth * 0.52;
    }

    // Clamp values for very large/small screens
    _logoSize = _logoSize.clamp(100.0, 200.0);
    _titleSize = _titleSize.clamp(24.0, 42.0);
    _subtitleSize = _subtitleSize.clamp(12.0, 20.0);
    _progressWidth = _progressWidth.clamp(150.0, 300.0);
  }

  @override
  void dispose() {
    _logoController.dispose();
    _pulseController.dispose();
    _textController.dispose();
    _particleController.dispose();
    _progressController.dispose();
    _shimmerController.dispose();
    _ringController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _calculateResponsiveSizes(context);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF2D2424),
              Color(0xFF1B1616),
              Color(0xFF241D1D),
              Color(0xFF1A1515),
            ],
            stops: [0.0, 0.35, 0.65, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Animated Background Particles
            _buildBackgroundParticles(),

            // Animated Gradient Overlay
            _buildGradientOverlay(),

            // Decorative Circles & Rings
            _buildDecorativeElements(),

            // Main Content
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          children: [
                            SizedBox(height: _screenHeight * 0.12),

                            // Animated Rings behind logo
                            _buildAnimatedRings(),

                            // Animated Logo
                            _buildAnimatedLogo(),

                            SizedBox(height: _screenHeight * 0.04),

                            // Animated Text
                            _buildAnimatedText(),

                            const Spacer(),

                            // Features Icons Row
                            _buildFeaturesRow(),

                            SizedBox(height: _screenHeight * 0.03),

                            // Progress Indicator
                            _buildProgressIndicator(),

                            SizedBox(height: _screenHeight * 0.02),

                            // Version & Copyright
                            _buildFooter(),

                            SizedBox(height: _screenHeight * 0.04),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundParticles() {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return CustomPaint(
          size: Size(_screenWidth, _screenHeight),
          painter: ParticlePainter(
            progress: _particleController.value,
            particleCount: _isTablet ? 80 : 50,
          ),
        );
      },
    );
  }

  Widget _buildGradientOverlay() {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.2 + (_pulseAnimation.value - 1.0) * 0.3,
                colors: [
                  Colors.transparent,
                  AppColors.primaryColor.withValues(alpha: 0.03),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDecorativeElements() {
    return Stack(
      children: [
        // Top left large glow
        Positioned(
          top: -_screenHeight * 0.15,
          left: -_screenWidth * 0.3,
          child: Container(
            width: _screenWidth * 0.8,
            height: _screenWidth * 0.8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primaryColor.withValues(alpha: 0.15),
                  AppColors.primaryColor.withValues(alpha: 0.05),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.4, 1.0],
              ),
            ),
          ),
        ),
        // Bottom right glow
        Positioned(
          bottom: -_screenHeight * 0.2,
          right: -_screenWidth * 0.25,
          child: Container(
            width: _screenWidth * 0.9,
            height: _screenWidth * 0.9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primaryColor.withValues(alpha: 0.12),
                  AppColors.primaryColor.withValues(alpha: 0.04),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
        ),
        // Center glow behind logo
        Positioned(
          top: _screenHeight * 0.15,
          left: 0,
          right: 0,
          child: Center(
            child: AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _pulseAnimation.value,
                  child: Container(
                    width: _logoSize * 1.8,
                    height: _logoSize * 1.8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.primaryColor.withValues(alpha: 0.25),
                          AppColors.primaryColor.withValues(alpha: 0.1),
                          AppColors.primaryColor.withValues(alpha: 0.02),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.3, 0.6, 1.0],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnimatedRings() {
    return SizedBox(
      height: _logoSize * 1.6,
      width: _logoSize * 1.6,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer ring
          AnimatedBuilder(
            animation: _ringController,
            builder: (context, child) {
              return Transform.scale(
                scale: 0.8 + (_ringAnimation.value * 0.2),
                child: Opacity(
                  opacity: _ringAnimation.value * 0.4,
                  child: Container(
                    width: _logoSize * 1.5,
                    height: _logoSize * 1.5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primaryColor.withValues(alpha: 0.3),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          // Middle ring
          AnimatedBuilder(
            animation: _ringController,
            builder: (context, child) {
              return Transform.scale(
                scale: 0.7 + (_ringAnimation.value * 0.3),
                child: Opacity(
                  opacity: _ringAnimation.value * 0.5,
                  child: Container(
                    width: _logoSize * 1.3,
                    height: _logoSize * 1.3,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primaryColor.withValues(alpha: 0.4),
                        width: 1,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          // Inner animated ring with gradient
          AnimatedBuilder(
            animation: _ringController,
            builder: (context, child) {
              return Transform.rotate(
                angle: _ringAnimation.value * math.pi * 0.5,
                child: Opacity(
                  opacity: _ringAnimation.value * 0.6,
                  child: Container(
                    width: _logoSize * 1.15,
                    height: _logoSize * 1.15,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.transparent,
                        width: 2,
                      ),
                      gradient: SweepGradient(
                        colors: [
                          Colors.transparent,
                          AppColors.primaryColor.withValues(alpha: 0.5),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedLogo() {
    return Transform.translate(
      offset: Offset(0, -_logoSize * 0.55),
      child: AnimatedBuilder(
        animation: _logoController,
        builder: (context, child) {
          return Transform.rotate(
            angle: _logoRotateAnimation.value,
            child: Transform.scale(
              scale: _logoScaleAnimation.value,
              child: Opacity(
                opacity: _logoOpacityAnimation.value,
                child: Container(
                  width: _logoSize,
                  height: _logoSize,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(_logoSize * 0.2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryColor.withValues(alpha: 0.6),
                        blurRadius: 50,
                        spreadRadius: 15,
                      ),
                      BoxShadow(
                        color: AppColors.primaryColor.withValues(alpha: 0.4),
                        blurRadius: 80,
                        spreadRadius: 25,
                      ),
                      BoxShadow(
                        color: const Color(0xFF1B1616).withValues(alpha: 0.8),
                        blurRadius: 30,
                        offset: const Offset(0, 20),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(_logoSize * 0.2),
                    child: Stack(
                      children: [
                        // Logo Image
                        Image.asset(
                          'assets/images/app_logo.png',
                          fit: BoxFit.cover,
                          width: _logoSize,
                          height: _logoSize,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                borderRadius:
                                    BorderRadius.circular(_logoSize * 0.2),
                              ),
                              child: Icon(
                                Icons.shopping_bag_rounded,
                                size: _logoSize * 0.5,
                                color: Colors.white,
                              ),
                            );
                          },
                        ),
                        // Shimmer overlay
                        AnimatedBuilder(
                          animation: _shimmerController,
                          builder: (context, child) {
                            return Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius:
                                      BorderRadius.circular(_logoSize * 0.2),
                                  gradient: LinearGradient(
                                    begin: Alignment(
                                        _shimmerAnimation.value - 1, -0.3),
                                    end:
                                        Alignment(_shimmerAnimation.value, 0.3),
                                    colors: [
                                      Colors.transparent,
                                      Colors.white.withValues(alpha: 0.15),
                                      Colors.transparent,
                                    ],
                                    stops: const [0.0, 0.5, 1.0],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAnimatedText() {
    return Transform.translate(
      offset: Offset(0, -_logoSize * 0.4),
      child: AnimatedBuilder(
        animation: _textController,
        builder: (context, child) {
          return Column(
            children: [
              // Main Title with gradient shimmer
              Transform.translate(
                offset: Offset(0, _textSlideAnimation.value),
                child: Opacity(
                  opacity: _textOpacityAnimation.value,
                  child: AnimatedBuilder(
                    animation: _shimmerController,
                    builder: (context, child) {
                      return ShaderMask(
                        shaderCallback: (bounds) {
                          return LinearGradient(
                            begin:
                                Alignment(_shimmerAnimation.value * 0.5 - 1, 0),
                            end: Alignment(_shimmerAnimation.value * 0.5, 0),
                            colors: const [
                              Colors.white,
                              Color(0xFFFFD700),
                              Colors.white,
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ).createShader(bounds);
                        },
                        child: Text(
                          'فين وبكام ؟',
                          style: TextStyle(
                            fontSize: _titleSize,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 2.0,
                            height: 1.2,
                            shadows: [
                              Shadow(
                                color: AppColors.primaryColor
                                    .withValues(alpha: 0.6),
                                blurRadius: 30,
                                offset: const Offset(0, 5),
                              ),
                              const Shadow(
                                color: Colors.black38,
                                blurRadius: 15,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              SizedBox(height: _screenHeight * 0.015),
              // Tagline with animated container
              Opacity(
                opacity: _taglineAnimation.value,
                child: Transform.scale(
                  scale: 0.8 + (_taglineAnimation.value * 0.2),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: _screenWidth * 0.06,
                      vertical: _screenHeight * 0.01,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: AppColors.primaryColor.withValues(alpha: 0.4),
                        width: 1.5,
                      ),
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaryColor.withValues(alpha: 0.15),
                          AppColors.primaryColor.withValues(alpha: 0.05),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryColor.withValues(alpha: 0.2),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          color: AppColors.accentGold,
                          size: _subtitleSize * 1.1,
                        ),
                        SizedBox(width: _screenWidth * 0.02),
                        Text(
                          'تسوق بذكاء',
                          style: TextStyle(
                            fontSize: _subtitleSize,
                            fontWeight: FontWeight.w700,
                            color: Colors.white.withValues(alpha: 0.95),
                            letterSpacing: 3,
                          ),
                        ),
                        SizedBox(width: _screenWidth * 0.02),
                        Icon(
                          Icons.auto_awesome,
                          color: AppColors.accentGold,
                          size: _subtitleSize * 1.1,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFeaturesRow() {
    return AnimatedBuilder(
      animation: _progressController,
      builder: (context, child) {
        return Opacity(
          opacity: (_progressAnimation.value * 2).clamp(0.0, 1.0),
          child: Transform.translate(
            offset:
                Offset(0, 20 * (1 - _progressAnimation.value.clamp(0.0, 1.0))),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: _screenWidth * 0.1),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildFeatureItem(
                      Icons.local_shipping_outlined, 'توصيل سريع'),
                  _buildFeatureItem(Icons.verified_outlined, 'جودة عالية'),
                  _buildFeatureItem(Icons.support_agent_outlined, 'دعم 24/7'),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeatureItem(IconData icon, String label) {
    final iconSize = _isTablet ? 28.0 : (_isSmallScreen ? 20.0 : 24.0);
    final labelSize = _isTablet ? 13.0 : (_isSmallScreen ? 10.0 : 11.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.all(_screenWidth * 0.03),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primaryColor.withValues(alpha: 0.15),
            border: Border.all(
              color: AppColors.primaryColor.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Icon(
            icon,
            color: AppColors.primaryColor,
            size: iconSize,
          ),
        ),
        SizedBox(height: _screenHeight * 0.008),
        Text(
          label,
          style: TextStyle(
            fontSize: labelSize,
            fontWeight: FontWeight.w600,
            color: Colors.white.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressIndicator() {
    return AnimatedBuilder(
      animation: _progressAnimation,
      builder: (context, child) {
        return Column(
          children: [
            // Floating Percentage Text
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.1),
                  width: 1,
                ),
              ),
              child: Text(
                '${(_progressAnimation.value * 100).toInt()}%',
                style: TextStyle(
                  fontSize: _isSmallScreen ? 16 : 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1,
                ),
              ),
            ),

            SizedBox(height: _screenHeight * 0.02),

            // Sleek Progress Bar
            Container(
              width: _progressWidth,
              height: 6,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: const Color(0xFF1B1616),
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.05),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Progress Fill
                  FractionallySizedBox(
                    widthFactor: _progressAnimation.value,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFCD3F24),
                            Color(0xFFFFC107),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color:
                                AppColors.primaryColor.withValues(alpha: 0.5),
                            blurRadius: 10,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        // Divider line
        Container(
          width: _progressWidth * 0.6,
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                Colors.white.withValues(alpha: 0.2),
                Colors.transparent,
              ],
            ),
          ),
        ),
        SizedBox(height: _screenHeight * 0.015),
        // Version
        Text(
          'الإصدار 1.0.0',
          style: TextStyle(
            fontSize: _isSmallScreen ? 10 : 12,
            color: Colors.white.withValues(alpha: 0.35),
            letterSpacing: 1.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: _screenHeight * 0.005),
        // Copyright
        Text(
          '© 2024 فين وبكام',
          style: TextStyle(
            fontSize: _isSmallScreen ? 9 : 10,
            color: Colors.white.withValues(alpha: 0.25),
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

// Enhanced Particle Painter with more dynamic particles
class ParticlePainter extends CustomPainter {
  final double progress;
  final int particleCount;

  ParticlePainter({
    required this.progress,
    this.particleCount = 50,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);
    final paint = Paint();

    for (int i = 0; i < particleCount; i++) {
      final x = random.nextDouble() * size.width;
      final baseY = random.nextDouble() * size.height;
      final speed = random.nextDouble() * 0.5 + 0.5;
      final y = (baseY + (progress * 150 * speed) + (i * 8)) % size.height;
      final baseRadius = random.nextDouble() * 2 + 0.5;
      final pulseOffset = math.sin(progress * math.pi * 2 + i) * 0.5;
      final radius = baseRadius + pulseOffset;
      final opacity = (random.nextDouble() * 0.25 + 0.08) *
          (1 - (y / size.height) * 0.3); // Fade towards bottom

      // Mix of primary color and warm tones
      final colorChoice = random.nextDouble();
      Color particleColor;
      if (colorChoice < 0.6) {
        particleColor = AppColors.primaryColor.withValues(alpha: opacity);
      } else if (colorChoice < 0.85) {
        particleColor = AppColors.accentGold.withValues(alpha: opacity * 0.7);
      } else {
        particleColor = Colors.white.withValues(alpha: opacity * 0.5);
      }

      paint.color = particleColor;
      canvas.drawCircle(Offset(x, y), radius.clamp(0.3, 3.0), paint);
    }
  }

  @override
  bool shouldRepaint(covariant ParticlePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
