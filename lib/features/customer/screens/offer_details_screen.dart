// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shebin_shop/constants/app_constants.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/methods/status_request.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/core/widgets/custom_loading_widget.dart';
import 'package:shebin_shop/data/repository_model.dart';
import 'package:shebin_shop/features/customer/repository/customer_home_repo.dart';
import 'package:shebin_shop/features/customer/screens/customer_product_details_screen.dart';
import 'package:shebin_shop/features/super_admin/models/offer_model.dart';

/// ═══════════════════════════════════════════════════════════════
/// OFFER DETAILS SCREEN - Modern Event-Style Design
/// ═══════════════════════════════════════════════════════════════

class OfferDetailsScreen extends StatefulWidget {
  final int offerId;
  final String? offerName;

  const OfferDetailsScreen({
    super.key,
    required this.offerId,
    this.offerName,
  });

  @override
  State<OfferDetailsScreen> createState() => _OfferDetailsScreenState();
}

class _OfferDetailsScreenState extends State<OfferDetailsScreen>
    with SingleTickerProviderStateMixin {
  OfferModel? offer;
  StatusRequest statusRequest = StatusRequest.initial;
  String? errorMessage;
  bool isFavorite = false;
  int _selectedTabIndex = 0;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  Timer? _countdownTimer;
  Duration? _remainingTime;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _loadOfferDetails();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    if (offer?.endDate == null) return;

    final endDate = DateTime.tryParse(offer!.endDate!);
    if (endDate == null) return;

    _updateRemainingTime(endDate);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateRemainingTime(endDate);
    });
  }

  void _updateRemainingTime(DateTime endDate) {
    final now = DateTime.now();
    if (endDate.isAfter(now)) {
      setState(() {
        _remainingTime = endDate.difference(now);
      });
    } else {
      _countdownTimer?.cancel();
      setState(() {
        _remainingTime = Duration.zero;
      });
    }
  }

  Future<void> _loadOfferDetails() async {
    setState(() {
      statusRequest = StatusRequest.loading;
    });

    RepositoryModel repositoryModel =
        await CustomerHomeRepo().getOfferById(widget.offerId);

    if (repositoryModel.success) {
      setState(() {
        offer = OfferModel.fromJson(repositoryModel.data);
        statusRequest = StatusRequest.success;
      });
      _animationController.forward();
      _startCountdown();
    } else {
      setState(() {
        errorMessage = repositoryModel.message;
        if (repositoryModel.statusCode == INTERNET_ERROR_CODE) {
          statusRequest = StatusRequest.offlineFailure;
        } else {
          statusRequest = StatusRequest.failure;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    switch (statusRequest) {
      case StatusRequest.loading:
        return const Center(child: CustomLoadingWidget());
      case StatusRequest.offlineFailure:
        return _buildNoInternetState();
      case StatusRequest.failure:
        return _buildErrorState();
      case StatusRequest.success:
        return _buildContent();
      default:
        return const Center(child: CustomLoadingWidget());
    }
  }

  Widget _buildNoInternetState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: AppColors.greyColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.wifi_off_rounded,
                size: 64.sp,
                color: AppColors.greyColor,
              ),
            ),
            verticalSpace(24),
            Text(
              'لا يوجد اتصال بالإنترنت',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.darkText,
              ),
            ),
            verticalSpace(8),
            Text(
              'يرجى التحقق من اتصالك بالإنترنت والمحاولة مرة أخرى',
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.greyColor,
              ),
              textAlign: TextAlign.center,
            ),
            verticalSpace(24),
            _buildRetryButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: 64.sp,
                color: Colors.red,
              ),
            ),
            verticalSpace(24),
            Text(
              'حدث خطأ',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.darkText,
              ),
            ),
            verticalSpace(8),
            Text(
              errorMessage ?? 'فشل في تحميل تفاصيل العرض',
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.greyColor,
              ),
              textAlign: TextAlign.center,
            ),
            verticalSpace(24),
            _buildRetryButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildRetryButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _loadOfferDetails,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: 16.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          elevation: 0,
        ),
        child: Text(
          'إعادة المحاولة',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderImage(),
                _buildOfferTitle(),
                _buildPriceSection(),
                _buildTabSection(),
                _buildSelectedTabContent(),
                verticalSpace(100),
              ],
            ),
          ),
          _buildBottomButton(),
        ],
      ),
    );
  }

  Widget _buildHeaderImage() {
    return Stack(
      children: [
        // Main Image
        SizedBox(
          height: 300.h,
          width: double.infinity,
          child: CachedNetworkImage(
            imageUrl: offer?.imageUrl ?? '',
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: AppColors.lightGrey,
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.primaryColor,
                  strokeWidth: 2,
                ),
              ),
            ),
            errorWidget: (context, url, error) => Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primaryColor,
                    AppColors.primaryDark,
                  ],
                ),
              ),
              child: Center(
                child: Icon(
                  Icons.local_offer_rounded,
                  size: 80.sp,
                  color: Colors.white.withOpacity(0.5),
                ),
              ),
            ),
          ),
        ),

        // Gradient overlay at bottom
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 100.h,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.3),
                ],
              ),
            ),
          ),
        ),

        // Back button
        Positioned(
          top: MediaQuery.of(context).padding.top + 10.h,
          left: 16.w,
          child: _buildCircleButton(
            icon: Icons.arrow_back_rounded,
            onTap: () => Navigator.pop(context),
          ),
        ),

        // Favorite button
        Positioned(
          top: MediaQuery.of(context).padding.top + 10.h,
          right: 16.w,
          child: _buildCircleButton(
            icon: isFavorite
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            iconColor: isFavorite ? AppColors.primaryColor : Colors.white,
            onTap: () {
              setState(() {
                isFavorite = !isFavorite;
              });
            },
          ),
        ),

        // Discount badge
        if (offer?.discountPercentage != null && offer!.discountPercentage! > 0)
          Positioned(
            bottom: 16.h,
            right: 16.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                '${offer!.discountPercentage!.toStringAsFixed(0)}% خصم',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCircleButton({
    required IconData icon,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44.w,
        height: 44.w,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          icon,
          color: iconColor ?? AppColors.darkText,
          size: 22.sp,
        ),
      ),
    );
  }

  Widget _buildOfferTitle() {
    return Padding(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product name / Offer title
          Text(
            offer?.productName ?? 'عرض خاص',
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.darkText,
              height: 1.3,
            ),
          ),
          verticalSpace(12),

          // Rating and status row
          Row(
            children: [
              // Status badge
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: (offer?.isActive ?? false)
                      ? AppColors.successColor.withOpacity(0.1)
                      : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8.w,
                      height: 8.w,
                      decoration: BoxDecoration(
                        color: (offer?.isActive ?? false)
                            ? AppColors.successColor
                            : Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    horizontalSpace(6),
                    Text(
                      (offer?.isActive ?? false) ? 'نشط' : 'غير نشط',
                      style: TextStyle(
                        color: (offer?.isActive ?? false)
                            ? AppColors.successColor
                            : Colors.red,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              horizontalSpace(12),

              // Optional rating simulation
              Icon(
                Icons.star_rounded,
                color: AppColors.accentGold,
                size: 18.sp,
              ),
              horizontalSpace(4),
              Text(
                '4.8',
                style: TextStyle(
                  color: AppColors.darkText,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                ' (194 تقييم)',
                style: TextStyle(
                  color: AppColors.greyColor,
                  fontSize: 12.sp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSection() {
    final hasDiscount =
        offer?.discountAmount != null && offer!.discountAmount! > 0;
    final originalPrice =
        (offer?.priceAfterDiscount ?? 0) + (offer?.discountAmount ?? 0);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppColors.primaryColor.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Price info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'السعر',
                  style: TextStyle(
                    color: AppColors.greyColor,
                    fontSize: 14.sp,
                  ),
                ),
                verticalSpace(4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${offer?.priceAfterDiscount ?? 0}',
                      style: TextStyle(
                        color: AppColors.primaryColor,
                        fontSize: 28.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    horizontalSpace(4),
                    Padding(
                      padding: EdgeInsets.only(bottom: 4.h),
                      child: Text(
                        'جنيه',
                        style: TextStyle(
                          color: AppColors.primaryColor,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (hasDiscount) ...[
                      horizontalSpace(12),
                      Padding(
                        padding: EdgeInsets.only(bottom: 4.h),
                        child: Text(
                          '$originalPrice جنيه',
                          style: TextStyle(
                            color: AppColors.greyColor,
                            fontSize: 14.sp,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // Savings badge
          if (hasDiscount)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                children: [
                  Text(
                    'وفر',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 12.sp,
                    ),
                  ),
                  Text(
                    '${offer?.discountAmount?.toStringAsFixed(0)} جنيه',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTabSection() {
    final tabs = ['تفاصيل العرض', 'المنتج', 'المدة'];

    return Container(
      margin: EdgeInsets.all(20.w),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final isSelected = _selectedTabIndex == index;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedTabIndex = index;
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                decoration: BoxDecoration(
                  color:
                      isSelected ? AppColors.primaryColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(12.r),
                  border: isSelected
                      ? null
                      : Border.all(color: AppColors.lightGrey, width: 1),
                ),
                child: Text(
                  tabs[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.greyColor,
                    fontSize: 14.sp,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSelectedTabContent() {
    switch (_selectedTabIndex) {
      case 0:
        return _buildDetailsTab();
      case 1:
        return _buildProductTab();
      case 2:
        return _buildDurationTab();
      default:
        return _buildDetailsTab();
    }
  }

  Widget _buildDetailsTab() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Description section
          if (offer?.description != null && offer!.description!.isNotEmpty) ...[
            _buildSectionTitle('الوصف'),
            verticalSpace(12),
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: AppColors.backgroundColor,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                offer!.description!,
                style: TextStyle(
                  color: AppColors.greyColor,
                  fontSize: 14.sp,
                  height: 1.6,
                ),
              ),
            ),
            verticalSpace(20),
          ],

          // Offer info cards
          _buildSectionTitle('معلومات العرض'),
          verticalSpace(12),
          _buildInfoCard(
            icon: Icons.percent_rounded,
            title: 'نسبة الخصم',
            value: '${offer?.discountPercentage?.toStringAsFixed(0) ?? 0}%',
            color: AppColors.primaryColor,
          ),
          verticalSpace(10),
          _buildInfoCard(
            icon: Icons.savings_rounded,
            title: 'قيمة التوفير',
            value: '${offer?.discountAmount?.toStringAsFixed(0) ?? 0} جنيه',
            color: AppColors.accentTeal,
          ),
        ],
      ),
    );
  }

  Widget _buildProductTab() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('المنتج'),
          verticalSpace(12),

          // Product card
          GestureDetector(
            onTap: () {
              if (offer?.productId != null) {
                navigateTo(CustomerProductDetailsScreen(
                  productId: offer!.productId!,
                  productName: offer!.productName ?? 'منتج',
                ));
              }
            },
            child: Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: AppColors.lightGrey),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Product icon
                  Container(
                    width: 60.w,
                    height: 60.w,
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(
                      Icons.shopping_bag_rounded,
                      color: AppColors.primaryColor,
                      size: 28.sp,
                    ),
                  ),
                  horizontalSpace(16),

                  // Product info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          offer?.productName ?? 'منتج',
                          style: TextStyle(
                            color: AppColors.darkText,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        verticalSpace(4),
                        Text(
                          'اضغط لعرض تفاصيل المنتج',
                          style: TextStyle(
                            color: AppColors.greyColor,
                            fontSize: 12.sp,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Arrow
                  Container(
                    width: 36.w,
                    height: 36.w,
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 20.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDurationTab() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Countdown timer
          if (_remainingTime != null && _remainingTime != Duration.zero) ...[
            _buildSectionTitle('الوقت المتبقي'),
            verticalSpace(12),
            _buildCountdownCard(),
            verticalSpace(20),
          ],

          // Date cards
          _buildSectionTitle('مدة العرض'),
          verticalSpace(12),
          Row(
            children: [
              Expanded(
                child: _buildDateCard(
                  title: 'تاريخ البداية',
                  date: _formatDate(offer?.startDate),
                  icon: Icons.play_circle_rounded,
                  color: AppColors.successColor,
                ),
              ),
              horizontalSpace(12),
              Expanded(
                child: _buildDateCard(
                  title: 'تاريخ النهاية',
                  date: _formatDate(offer?.endDate),
                  icon: Icons.stop_circle_rounded,
                  color: AppColors.accentRose,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCountdownCard() {
    final days = _remainingTime!.inDays;
    final hours = _remainingTime!.inHours % 24;
    final minutes = _remainingTime!.inMinutes % 60;
    final seconds = _remainingTime!.inSeconds % 60;

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.timer_rounded, color: Colors.white, size: 20.sp),
              horizontalSpace(8),
              Text(
                'ينتهي العرض خلال',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          verticalSpace(16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildTimeUnit(days.toString().padLeft(2, '0'), 'يوم'),
              _buildTimeDivider(),
              _buildTimeUnit(hours.toString().padLeft(2, '0'), 'ساعة'),
              _buildTimeDivider(),
              _buildTimeUnit(minutes.toString().padLeft(2, '0'), 'دقيقة'),
              _buildTimeDivider(),
              _buildTimeUnit(seconds.toString().padLeft(2, '0'), 'ثانية'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeUnit(String value, String label) {
    return Column(
      children: [
        Container(
          width: 50.w,
          padding: EdgeInsets.symmetric(vertical: 10.h),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        verticalSpace(6),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 11.sp,
          ),
        ),
      ],
    );
  }

  Widget _buildTimeDivider() {
    return Text(
      ':',
      style: TextStyle(
        color: Colors.white,
        fontSize: 22.sp,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildDateCard({
    required String title,
    required String date,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20.sp),
              horizontalSpace(8),
              Text(
                title,
                style: TextStyle(
                  color: AppColors.greyColor,
                  fontSize: 12.sp,
                ),
              ),
            ],
          ),
          verticalSpace(8),
          Text(
            date,
            style: TextStyle(
              color: AppColors.darkText,
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: AppColors.darkText,
        fontSize: 18.sp,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.lightGrey),
      ),
      child: Row(
        children: [
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: color, size: 22.sp),
          ),
          horizontalSpace(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.greyColor,
                    fontSize: 12.sp,
                  ),
                ),
                verticalSpace(2),
                Text(
                  value,
                  style: TextStyle(
                    color: AppColors.darkText,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: ElevatedButton(
            onPressed: () {
              if (offer?.productId != null) {
                navigateTo(CustomerProductDetailsScreen(
                  productId: offer!.productId!,
                  productName: offer!.productName ?? 'منتج',
                ));
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: 16.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              elevation: 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_cart_rounded, size: 22.sp),
                horizontalSpace(10),
                Text(
                  'عرض المنتج',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'غير محدد';
    try {
      final date = DateTime.parse(dateString);
      final months = [
        'يناير',
        'فبراير',
        'مارس',
        'أبريل',
        'مايو',
        'يونيو',
        'يوليو',
        'أغسطس',
        'سبتمبر',
        'أكتوبر',
        'نوفمبر',
        'ديسمبر'
      ];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}
