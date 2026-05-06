import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:shebin_shop/core/styles/app_colors.dart';

/// Professional Custom Loader with Rust & Coffee Theme
class CustomLoadingWidget extends StatefulWidget {
  final String? message;
  final bool isFullScreen;
  final double size;

  const CustomLoadingWidget({
    super.key,
    this.message,
    this.isFullScreen = false,
    this.size = 50.0,
  });

  @override
  State<CustomLoadingWidget> createState() => _CustomLoadingWidgetState();
}

class _CustomLoadingWidgetState extends State<CustomLoadingWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotateAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _pulseAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.2), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _rotateAnimation = Tween(begin: 0.0, end: 2 * math.pi).animate(
      CurvedAnimation(parent: _controller, curve: Curves.linear),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isFullScreen) {
      return Container(
        color: Colors.black.withValues(alpha: 0.7),
        child: Center(
          child: _buildLoaderContent(),
        ),
      );
    }

    return Center(child: _buildLoaderContent());
  }

  Widget _buildLoaderContent() {
    // Scale everything based on the requested size (default 50)
    final scale = widget.size / 50.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1. Icon Stack with Pulse
        Stack(
          alignment: Alignment.center,
          children: [
            // Outer rotating ring
            AnimatedBuilder(
              animation: _rotateAnimation,
              builder: (context, child) {
                return Transform.rotate(
                  angle: _rotateAnimation.value,
                  child: Container(
                    width: widget.size,
                    height: widget.size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: SweepGradient(
                        colors: [
                          AppColors.primaryColor.withValues(alpha: 0.0),
                          AppColors.primaryColor.withValues(alpha: 0.5),
                          AppColors.primaryColor,
                        ],
                        stops: const [0.0, 0.7, 1.0],
                      ),
                    ),
                  ),
                );
              },
            ),
            // Inner glowing background
            ScaleTransition(
              scale: _pulseAnimation,
              child: Container(
                padding: EdgeInsets.all(12 * scale),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryColor.withValues(alpha: 0.1),
                ),
              ),
            ),
            // Icon
            Icon(
              Icons.shopping_bag_outlined,
              color: AppColors.primaryColor,
              size: widget.size * 0.48, // Proportional icon size
            ),
          ],
        ),

        if (widget.message != null) ...[
          SizedBox(height: 16 * scale),
          // 2. Loading Text
          Text(
            widget.message!,
            style: TextStyle(
              color: AppColors.primaryColor,
              fontSize: 14 * scale,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ],

        SizedBox(height: 12 * scale),

        // 3. Mini Indeterminate Bar
        SizedBox(
          width: widget.size * 1.6,
          height: 3 * scale,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2 * scale),
            child: LinearProgressIndicator(
              backgroundColor: AppColors.primaryColor.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColors.primaryColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
