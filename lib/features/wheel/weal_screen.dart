import 'package:flutter/material.dart';
import 'package:flutter_fortune_wheel/flutter_fortune_wheel.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/core/methods/handle_request_view.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/methods/send_whatsapp_message.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/core/widgets/main_button.dart';
import 'dart:async';
import 'package:shebin_shop/features/wheel/wheel_provider.dart';
import 'package:shebin_shop/features/wheel/whell_model.dart';

class LuckWheel extends StatelessWidget {
  const LuckWheel({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => WheelProvider()..getWheelData(),
      child: Scaffold(
        body: Consumer<WheelProvider>(
          builder: (context, provider, child) {
            return handleRequestView(
              statusRequest: provider.statusRequest,
              errorMessage: provider.errorMessage ?? "هناك مشكله ما",
              refresh: () => provider.getWheelData(),
              body: LuckyWheelPage(
                wheelModel: provider.wheelModel,
              ),
            );
          },
        ),
      ),
    );
  }
}

class LuckyWheelPage extends StatefulWidget {
  const LuckyWheelPage({super.key, required this.wheelModel});
  final WheelModel wheelModel;

  @override
  createState() => _LuckyWheelPageState();
}

class _LuckyWheelPageState extends State<LuckyWheelPage>
    with TickerProviderStateMixin {
  List<String> items = [];
  List<Color> itemColors = [];
  final StreamController<int> selected = StreamController<int>();
  bool _isSpinning = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Modern gradient colors for the wheel
  final List<List<Color>> wheelGradients = [
    [const Color(0xFFFF6B35), const Color(0xFFE5541F)], // Orange
    [const Color(0xFF004E64), const Color(0xFF006D8F)], // Teal
    [
      const Color(0xFF25A18E),
      const Color(0xFF1E8A7A)
    ], // Green010187360100010186052460101860524601004399119
    [const Color(0xFFFFB347), const Color(0xFFFF9500)], // Gold
    [const Color(0xFF9B59B6), const Color(0xFF8E44AD)], // Purple
    [const Color(0xFF3498DB), const Color(0xFF2980B9)], // Blue
    [const Color(0xFFE74C3C), const Color(0xFFC0392B)], // Red
    [const Color(0xFF1ABC9C), const Color(0xFF16A085)], // Emerald
    [const Color(0xFFF39C12), const Color(0xFFD35400)], // Amber
    [const Color(0xFF2ECC71), const Color(0xFF27AE60)], // Success Green
    [const Color(0xFFE91E63), const Color(0xFFC2185B)], // Pink
    [const Color(0xFF00BCD4), const Color(0xFF0097A7)], // Cyan
  ];

  Color getColorForIndex(int index) {
    return wheelGradients[index % wheelGradients.length][0];
  }

  @override
  void initState() {
    super.initState();
    _setupPulseAnimation();
    _initItems();
  }

  void _setupPulseAnimation() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  void _initItems() {
    items = widget.wheelModel.prizes?.map((e) => e.name ?? '').toList() ?? [];
    itemColors =
        List.generate(items.length, (index) => getColorForIndex(index));
  }

  @override
  void dispose() {
    selected.close();
    _pulseController.dispose();
    super.dispose();
  }

  void _spinWheel() async {
    if (_isSpinning) return;

    if (widget.wheelModel.isTry == false ||
        widget.wheelModel.orderOfSpin == 0 ||
        widget.wheelModel.prize == null) {
      _showMessageDialog(widget.wheelModel.message ?? 'لا يمكنك اللف الآن');
      return;
    }

    setState(() => _isSpinning = true);
    _pulseController.stop();

    int index = items.indexOf(widget.wheelModel.prize!);
    if (index != -1) {
      selected.add(index);
    }
  }

  void _onSpinComplete() {
    setState(() => _isSpinning = false);
    _pulseController.repeat(reverse: true);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _buildResultDialog(),
    );
  }

  void _showMessageDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.info_outline_rounded,
              size: 50.sp,
              color: AppColors.primaryColor,
            ),
            verticalSpace(16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'حسناً',
              style: TextStyle(
                color: AppColors.primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultDialog() {
    final isWinner = widget.wheelModel.isWinner == true;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Container(
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24.r),
          gradient: isWinner
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primaryColor.withOpacity(0.1),
                    Colors.white,
                  ],
                )
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              width: 80.w,
              height: 80.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: isWinner
                    ? AppColors.sunsetGradient
                    : LinearGradient(
                        colors: [Colors.grey.shade400, Colors.grey.shade600],
                      ),
                boxShadow: [
                  BoxShadow(
                    color: (isWinner ? AppColors.primaryColor : Colors.grey)
                        .withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(
                isWinner
                    ? Icons.celebration_rounded
                    : Icons.sentiment_neutral_rounded,
                size: 40.sp,
                color: Colors.white,
              ),
            ),
            verticalSpace(20),

            // Title
            Text(
              isWinner ? '🎉 مبروك! 🎉' : 'حظاً أوفر',
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
                color: isWinner ? AppColors.primaryColor : Colors.grey.shade700,
              ),
            ),
            verticalSpace(12),

            // Message
            Text(
              widget.wheelModel.message ?? '',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.grey.shade700,
                height: 1.4,
              ),
            ),
            verticalSpace(24),

            // Action Buttons
            if (isWinner) ...[
              MainButton(
                title: "تواصل معنا عبر واتساب",
                onPressed: () {
                  sendWhatsappMessage();
                },
              ),
              verticalSpace(12),
            ],

            // Close Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  side: BorderSide(color: AppColors.primaryColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  'إغلاق',
                  style: TextStyle(
                    color: AppColors.primaryColor,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primaryColor,
              AppColors.primaryDark,
              const Color(0xFF1A1A2E),
            ],
            stops: const [0.0, 0.3, 1.0],
          ),
        ),
        child: SafeArea(
          child: widget.wheelModel.prizes?.isEmpty ?? true
              ? _buildEmptyState()
              : _buildWheelContent(),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.casino_outlined,
            size: 80.sp,
            color: Colors.white38,
          ),
          verticalSpace(20),
          Text(
            'لا يوجد جوائز متاحة حالياً',
            style: TextStyle(
              fontSize: 18.sp,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWheelContent() {
    return Column(
      children: [
        // App Bar
        _buildAppBar(),

        // Main Content
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              children: [
                verticalSpace(20),

                // Spins Remaining
                _buildSpinsIndicator(),
                verticalSpace(30),

                // Wheel
                _buildWheel(),
                verticalSpace(40),

                // Spin Button
                _buildSpinButton(),
                verticalSpace(30),

                // Instructions
                _buildInstructions(),
                verticalSpace(20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Row(
        children: [
          // Back Button
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                ),
              ),
              child: Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white,
                size: 20.sp,
              ),
            ),
          ),
          horizontalSpace(16),

          // Title
          Expanded(
            child: Text(
              'عجلة الحظ',
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),

          // Prize Icon
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              gradient: AppColors.sunsetGradient,
              borderRadius: BorderRadius.circular(14.r),
              boxShadow: [
                BoxShadow(
                  color: AppColors.accentGold.withOpacity(0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Icons.emoji_events_rounded,
              color: Colors.white,
              size: 22.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpinsIndicator() {
    final spinsLeft = widget.wheelModel.orderOfSpin ?? 0;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(50.r),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.refresh_rounded,
            color: AppColors.accentGold,
            size: 22.sp,
          ),
          horizontalSpace(10),
          Text(
            'عدد اللفات المتبقية: ',
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.white70,
            ),
          ),
          Text(
            '$spinsLeft',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.accentGold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWheel() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _isSpinning ? 1.0 : _pulseAnimation.value,
          child: child,
        );
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer Glow
          Container(
            width: 320.w,
            height: 320.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryColor.withOpacity(0.5),
                  blurRadius: 40,
                  spreadRadius: 10,
                ),
                BoxShadow(
                  color: AppColors.accentGold.withOpacity(0.3),
                  blurRadius: 60,
                  spreadRadius: 20,
                ),
              ],
            ),
          ),

          // Wheel Border
          Container(
            width: 310.w,
            height: 310.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.accentGold,
                  AppColors.primaryColor,
                  AppColors.accentGold,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
          ),

          // Fortune Wheel
          SizedBox(
            height: 290.w,
            width: 290.w,
            child: FortuneWheel(
              animateFirst: false,
              selected: selected.stream,
              duration: const Duration(seconds: 5),
              onAnimationEnd: _onSpinComplete,
              physics: CircularPanPhysics(
                duration: const Duration(seconds: 1),
                curve: Curves.decelerate,
              ),
              indicators: [
                FortuneIndicator(
                  alignment: Alignment.topCenter,
                  child: Container(
                    width: 40.w,
                    height: 50.w,
                    decoration: BoxDecoration(
                      gradient: AppColors.sunsetGradient,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(20.r),
                        bottomRight: Radius.circular(20.r),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryColor.withOpacity(0.5),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.arrow_drop_down_rounded,
                      color: Colors.white,
                      size: 36.sp,
                    ),
                  ),
                ),
              ],
              items: [
                for (int i = 0; i < items.length; i++)
                  FortuneItem(
                    child: Padding(
                      padding: EdgeInsets.only(left: 8.w),
                      child: Text(
                        items[i],
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12.sp,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 4,
                              offset: const Offset(1, 1),
                            ),
                          ],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    style: FortuneItemStyle(
                      color: itemColors[i],
                      borderColor: Colors.white.withOpacity(0.3),
                      borderWidth: 1,
                    ),
                  ),
              ],
            ),
          ),

          // Center Circle
          Container(
            width: 60.w,
            height: 60.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white,
                  Colors.grey.shade200,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Container(
              margin: EdgeInsets.all(6.w),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.primaryGradient,
              ),
              child: Icon(
                Icons.star_rounded,
                color: Colors.white,
                size: 28.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpinButton() {
    return GestureDetector(
      onTap: _isSpinning ? null : _spinWheel,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 50.w, vertical: 18.h),
        decoration: BoxDecoration(
          gradient: _isSpinning
              ? LinearGradient(
                  colors: [Colors.grey.shade600, Colors.grey.shade700],
                )
              : AppColors.sunsetGradient,
          borderRadius: BorderRadius.circular(50.r),
          boxShadow: _isSpinning
              ? []
              : [
                  BoxShadow(
                    color: AppColors.primaryColor.withOpacity(0.5),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_isSpinning)
              SizedBox(
                width: 22.w,
                height: 22.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            else
              Icon(
                Icons.touch_app_rounded,
                color: Colors.white,
                size: 24.sp,
              ),
            horizontalSpace(12),
            Text(
              _isSpinning ? 'جاري اللف...' : 'لف العجلة!',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructions() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                color: AppColors.accentGold,
                size: 20.sp,
              ),
              horizontalSpace(8),
              Text(
                'كيف تلعب؟',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          verticalSpace(12),
          Text(
            'اضغط على زر "لف العجلة" وانتظر حتى تتوقف العجلة لمعرفة جائزتك!',
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.white70,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class LuckWheelWidget extends StatefulWidget {
  const LuckWheelWidget({super.key, required this.wheelModel});
  final WheelModel wheelModel;

  @override
  State<LuckWheelWidget> createState() => _LuckWheelWidgetState();
}

class _LuckWheelWidgetState extends State<LuckWheelWidget>
    with SingleTickerProviderStateMixin {
  List<String> items = [];
  List<Color> itemColors = [];
  final StreamController<int> selected = StreamController<int>();
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  final List<Color> wheelColors = [
    const Color(0xFFFF6B35), // Orange
    const Color(0xFF004E64), // Teal
    const Color(0xFF25A18E), // Green
    const Color(0xFFFFB347), // Gold
    const Color(0xFF9B59B6), // Purple
    const Color(0xFF3498DB), // Blue
    const Color(0xFFE74C3C), // Red
    const Color(0xFF1ABC9C), // Emerald
  ];

  @override
  void initState() {
    super.initState();
    items = widget.wheelModel.prizes?.map((e) => e.name ?? '').toList() ?? [];
    itemColors = List.generate(
      items.length,
      (index) => wheelColors[index % wheelColors.length],
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.98, end: 1.02).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    selected.close();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(8.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header with icon and title
          _buildHeader(),
          verticalSpace(20),

          // Animated Wheel
          _buildAnimatedWheel(),
          verticalSpace(24),

          // Spins remaining indicator
          _buildSpinsIndicator(),
          verticalSpace(20),

          // Action Button
          _buildActionButton(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Trophy Icon with glow
        Container(
          width: 60.w,
          height: 60.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.sunsetGradient,
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryColor.withOpacity(0.4),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Icon(
            Icons.emoji_events_rounded,
            size: 32.sp,
            color: Colors.white,
          ),
        ),
        verticalSpace(16),
        Text(
          'عجلة الحظ 🎯',
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.darkText,
          ),
        ),
        verticalSpace(6),
        Text(
          'جرب حظك واربح جوائز رائعة!',
          style: TextStyle(
            fontSize: 13.sp,
            color: AppColors.greyColor,
          ),
        ),
      ],
    );
  }

  Widget _buildAnimatedWheel() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: child,
        );
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer glow ring
          Container(
            width: 230.w,
            height: 230.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primaryColor.withOpacity(0.2),
                  Colors.transparent,
                ],
              ),
            ),
          ),

          // Decorative ring
          Container(
            width: 220.w,
            height: 220.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.accentGold,
                  AppColors.primaryColor,
                  AppColors.accentGold,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryColor.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
          ),

          // Fortune Wheel
          SizedBox(
            height: 200.w,
            width: 200.w,
            child: FortuneWheel(
              animateFirst: false,
              selected: selected.stream,
              onAnimationStart: () {
                int index = items.indexOf(widget.wheelModel.prize ?? '');
                if (index != -1) {
                  selected.add(index);
                }
                setState(() {});
              },
              onAnimationEnd: () {
                _showResultDialog();
              },
              physics: CircularPanPhysics(
                duration: const Duration(seconds: 1),
                curve: Curves.decelerate,
              ),
              indicators: [
                FortuneIndicator(
                  alignment: Alignment.topCenter,
                  child: Container(
                    width: 30.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      gradient: AppColors.sunsetGradient,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(15.r),
                        bottomRight: Radius.circular(15.r),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryColor.withOpacity(0.5),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.arrow_drop_down_rounded,
                      color: Colors.white,
                      size: 28.sp,
                    ),
                  ),
                ),
              ],
              items: [
                for (int i = 0; i < items.length; i++)
                  FortuneItem(
                    child: Padding(
                      padding: EdgeInsets.only(left: 6.w),
                      child: Text(
                        items[i],
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 10.sp,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 3,
                              offset: const Offset(1, 1),
                            ),
                          ],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    style: FortuneItemStyle(
                      color: itemColors[i],
                      borderColor: Colors.white.withOpacity(0.4),
                      borderWidth: 1,
                    ),
                  ),
              ],
            ),
          ),

          // Center star
          Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white,
                  Colors.grey.shade100,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Container(
              margin: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.primaryGradient,
              ),
              child: Icon(
                Icons.star_rounded,
                color: Colors.white,
                size: 20.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpinsIndicator() {
    final spinsLeft = widget.wheelModel.orderOfSpin ?? 0;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(30.r),
        border: Border.all(
          color: AppColors.primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(6.w),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.refresh_rounded,
              color: AppColors.primaryColor,
              size: 18.sp,
            ),
          ),
          horizontalSpace(10),
          Text(
            'عدد اللفات: ',
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.greyColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              '$spinsLeft',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton() {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        navigateTo(const LuckWheel());
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryColor.withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.casino_rounded,
              color: Colors.white,
              size: 22.sp,
            ),
            horizontalSpace(10),
            Text(
              'جرب حظك الآن!',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showResultDialog() {
    final isWinner = widget.wheelModel.isWinner == true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Container(
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24.r),
            gradient: isWinner
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primarySurface,
                      Colors.white,
                    ],
                  )
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 70.w,
                height: 70.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: isWinner
                      ? AppColors.sunsetGradient
                      : LinearGradient(
                          colors: [Colors.grey.shade400, Colors.grey.shade600],
                        ),
                  boxShadow: [
                    BoxShadow(
                      color: (isWinner ? AppColors.primaryColor : Colors.grey)
                          .withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(
                  isWinner
                      ? Icons.celebration_rounded
                      : Icons.sentiment_neutral_rounded,
                  size: 36.sp,
                  color: Colors.white,
                ),
              ),
              verticalSpace(16),
              Text(
                isWinner ? '🎉 مبروك! 🎉' : 'حظاً أوفر',
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  color:
                      isWinner ? AppColors.primaryColor : Colors.grey.shade700,
                ),
              ),
              verticalSpace(10),
              Text(
                widget.wheelModel.message ?? '',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15.sp,
                  color: Colors.grey.shade700,
                  height: 1.4,
                ),
              ),
              verticalSpace(20),
              if (isWinner)
                MainButton(
                  title: "تواصل معنا عبر واتساب",
                  onPressed: () => sendWhatsappMessage(),
                ),
              if (isWinner) verticalSpace(12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    side: BorderSide(color: AppColors.primaryColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(
                    'إغلاق',
                    style: TextStyle(
                      color: AppColors.primaryColor,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
