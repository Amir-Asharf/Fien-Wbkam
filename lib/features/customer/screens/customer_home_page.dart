import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/constants/cache_helper.dart';
import 'package:shebin_shop/core/methods/handle_request_view.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/styles/app_assets.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/features/customer/providers/customer_home_provider.dart';
import 'package:shebin_shop/features/customer/screens/cart_screen.dart';
import 'package:shebin_shop/features/customer/screens/custome_shop_by_category.dart';
import 'package:shebin_shop/features/customer/screens/customer_product_details_screen.dart';
import 'package:shebin_shop/features/notifications/notifications_provider.dart';
import 'package:shebin_shop/features/notifications/notifications_screen.dart';
import 'package:shebin_shop/features/super_admin/models/offer_model.dart';
import 'package:shebin_shop/features/vendor/models/product_model.dart';
import 'package:shebin_shop/features/wheel/weal_screen.dart';
import 'package:shebin_shop/features/chat/conversations_list_screen.dart';
import 'package:shebin_shop/features/customer/screens/offer_details_screen.dart';

class CustomerHomePage extends StatefulWidget {
  const CustomerHomePage({super.key});

  @override
  State<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends State<CustomerHomePage> {
  late ScrollController _scrollController;
  bool _isAppBarCollapsed = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  void _onScroll() {
    final isCollapsed = _scrollController.offset > 100;
    if (isCollapsed != _isAppBarCollapsed) {
      setState(() => _isAppBarCollapsed = isCollapsed);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ChangeNotifierProvider(
        create: (context) => CustomerHomeProvider()..getHomeData(),
        child: Scaffold(
          backgroundColor: AppColors.backgroundColor,
          body: Consumer<CustomerHomeProvider>(
            builder: (context, provider, child) {
              return handleRequestView(
                statusRequest: provider.statusRequest,
                errorMessage: provider.errorMessage ?? "حدث خطأ",
                refresh: () => provider.getHomeData(),
                body: RefreshIndicator(
                  color: AppColors.whiteColor,
                  backgroundColor: AppColors.primaryColor,
                  strokeWidth: 2.5,
                  displacement: 80,
                  onRefresh: () async {
                    HapticFeedback.mediumImpact();
                    await provider.getHomeData();
                  },
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    slivers: [
                      _buildPremiumAppBar(context),
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Quick Actions
                            _buildQuickActions(provider),

                            // Categories Section
                            _buildCategoriesSection(provider),

                            // Offers Section
                            if (provider.offers.isNotEmpty)
                              _buildOffersSection(provider),

                            // Featured Products
                            if (provider.products.isNotEmpty)
                              _buildFeaturedProducts(provider),

                            verticalSpace(120),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // PREMIUM APP BAR
  // ═══════════════════════════════════════════════════════════════

  Widget _buildPremiumAppBar(BuildContext context) {
    final userName = CacheHelper().getData(key: "userName") ?? "ضيف";
    final isLoggedIn = CacheHelper().getData(key: "TOKEN") != null;

    return SliverAppBar(
      expandedHeight: 220.h,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor:
          _isAppBarCollapsed ? AppColors.primaryColor : Colors.transparent,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFbf360c), // Deep Rust
                Color(0xFFd84315),
                Color(0xFFe64a19), // Rust Orange
              ],
            ),
          ),
          child: Stack(
            children: [
              // Decorative circles for texture
              Positioned(
                top: -80,
                right: -40,
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
              ),
              Positioned(
                bottom: 20,
                left: -20,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
              ),

              // Content
              SafeArea(
                child: Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                  child: Column(
                    children: [
                      // Top Row: Logo & Actions
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Logo Section (Right in RTL)
                          Row(
                            children: [
                              Container(
                                width: 44.w,
                                height: 44.w,
                                padding: EdgeInsets.all(4.w),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14.r),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.1),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: Image.asset(Assets.logo),
                              ),
                              horizontalSpace(12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'فين وبكام ؟',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.bold,
                                      height: 1.1,
                                    ),
                                  ),
                                  Text(
                                    'تسوق بذكاء',
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.9),
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          // Actions (Left in RTL)
                          Row(
                            children: [
                              Consumer<NotificationsProvider>(
                                builder: (context, provider, _) =>
                                    _buildBadgedActionIcon(
                                  icon: Icons.notifications_rounded,
                                  badgeCount: provider.unreadNotificationsCount,
                                  onTap: () =>
                                      navigateTo(NotificationsScreen()),
                                ),
                              ),
                              horizontalSpace(10),
                              // Chat Icon
                              _buildBadgedActionIcon(
                                icon: Icons.chat_bubble_rounded,
                                onTap: () =>
                                    navigateTo(const ConversationsListScreen()),
                                // You might want to bind this to unread chat count in the future
                                badgeCount: 0,
                              ),
                              horizontalSpace(10),
                              Consumer<NotificationsProvider>(
                                builder: (context, provider, _) =>
                                    _buildBadgedActionIcon(
                                  icon: Icons.shopping_cart_rounded,
                                  badgeCount: provider.basketCount,
                                  onTap: () => navigateTo(CartScreen()),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const Spacer(),

                      // Welcome/Hero Card
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(24.r),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            // Time Badge (Left in RTL)
                            _buildTimeBadge(),

                            const Spacer(),

                            // Greeting Text
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.wb_sunny_rounded,
                                        color: Colors.amber, size: 16.sp),
                                    horizontalSpace(4),
                                    Text(
                                      _getGreeting(),
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14.sp,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  userName,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),

                            horizontalSpace(12),

                            // Wave Icon (Right in RTL)
                            Container(
                              width: 48.w,
                              height: 48.w,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.waving_hand_rounded,
                                  color: Colors.white,
                                  size: 26.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      verticalSpace(10),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadgedActionIcon({
    required IconData icon,
    required VoidCallback onTap,
    int badgeCount = 0,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44.w,
        height: 44.w,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 22.sp),
            if (badgeCount > 0)
              Positioned(
                top: -6,
                right: -6,
                child: Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  constraints: BoxConstraints(
                    minWidth: 18.w,
                    minHeight: 18.w,
                  ),
                  child: Center(
                    child: Text(
                      badgeCount > 99 ? '99+' : badgeCount.toString(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.bold,
                        height: 1,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeBadge() {
    return StreamBuilder(
      stream: Stream.periodic(const Duration(seconds: 1)),
      builder: (context, snapshot) {
        final now = DateTime.now();
        final hour =
            now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour);
        final timeStr = "$hour:${now.minute.toString().padLeft(2, '0')}";
        final period = now.hour >= 12 ? 'م' : 'ص';

        return Container(
          width: 55.w,
          height: 55.w,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                timeStr,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  height: 1,
                ),
              ),
              verticalSpace(2),
              Text(
                period,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 12.sp,
                  height: 1,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'صباح الخير';
    if (hour < 17) return 'مساء النور';
    return 'مساء الخير';
  }

  // ═══════════════════════════════════════════════════════════════
  // QUICK ACTIONS (STATS)
  // ═══════════════════════════════════════════════════════════════

  Widget _buildQuickActions(CustomerHomeProvider provider) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      child: Row(
        children: [
          Expanded(
            child: _buildQuickActionCard(
              icon: Icons.local_offer_rounded,
              title: "المنتجات",
              value: "${provider.products.length}",
              iconColor: Colors.white,
              iconBg: const LinearGradient(
                  colors: [Color(0xFFFFA000), Color(0xFFFFC107)]),
            ),
          ),
          horizontalSpace(12),
          Expanded(
            child: _buildQuickActionCard(
              icon: Icons.discount_rounded,
              title: "العروض",
              value: "${provider.offers.length}",
              iconColor: Colors.white,
              iconBg: const LinearGradient(
                  colors: [Color(0xFF009688), Color(0xFF00796B)]),
            ),
          ),
          horizontalSpace(12),
          Expanded(
            child: _buildQuickActionCard(
              icon: Icons.category_rounded,
              title: "الأقسام",
              value: "${provider.categories.length}",
              iconColor: Colors.white,
              iconBg: const LinearGradient(
                  colors: [Color(0xFFD32F2F), Color(0xFFE64A19)]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String title,
    required String value,
    required Color iconColor,
    required Gradient iconBg,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              gradient: iconBg,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(
                  color: (iconBg as LinearGradient)
                      .colors
                      .first
                      .withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: iconColor, size: 24.sp),
          ),
          verticalSpace(12),
          Text(
            value,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF241D1D),
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // CATEGORIES SECTION
  // ═══════════════════════════════════════════════════════════════

  Widget _buildCategoriesSection(CustomerHomeProvider provider) {
    return Container(
      margin: EdgeInsets.only(top: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            icon: Icons.apps_rounded,
            title: 'تصفح الأقسام',
            gradient: AppColors.primaryGradient,
          ),
          verticalSpace(16),
          if (provider.categories.isEmpty)
            _buildEmptyState(
              icon: Icons.category_outlined,
              message: 'لا توجد أقسام متاحة',
            )
          else
            SizedBox(
              height: 115.h,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                itemCount: provider.categories.length,
                itemBuilder: (context, index) {
                  return _buildCategoryCard(provider.categories[index], index);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(dynamic category, int index) {
    // Alternate colors for visual interest
    final colors = [
      AppColors.primaryColor,
      AppColors.accentTeal,
      AppColors.accentViolet,
      AppColors.accentRose,
    ];
    final color = colors[index % colors.length];

    return GestureDetector(
      onTap: () => navigateTo(CustomeShopByCategory(
        catdId: category.id!,
        catdName: category.categoryName!,
      )),
      child: Container(
        width: 90.w,
        margin: EdgeInsets.only(right: 12.w),
        child: Column(
          children: [
            Container(
              width: 72.w,
              height: 72.w,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: color.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18.r),
                child: CachedNetworkImage(
                  imageUrl: category.image ?? '',
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Center(
                    child:
                        Icon(Icons.category_rounded, color: color, size: 32.sp),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: color.withOpacity(0.2),
                    child:
                        Icon(Icons.category_rounded, color: color, size: 32.sp),
                  ),
                ),
              ),
            ),
            verticalSpace(8),
            Text(
              category.categoryName ?? 'قسم',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.darkText,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // OFFERS SECTION
  // ═══════════════════════════════════════════════════════════════

  Widget _buildOffersSection(CustomerHomeProvider provider) {
    return Container(
      margin: EdgeInsets.only(top: 28.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            icon: Icons.local_fire_department_rounded,
            title: 'العروض الحصرية',
            gradient: AppColors.sunsetGradient,
            subtitle: '${provider.offers.length} عرض متاح',
          ),
          verticalSpace(16),
          SizedBox(
            height: 190.h,
            child: Swiper(
              itemCount:
                  provider.offers.length > 5 ? 5 : provider.offers.length,
              viewportFraction: 0.9,
              scale: 0.95,
              autoplay: true,
              autoplayDelay: 4500,
              pagination: SwiperPagination(
                alignment: Alignment.bottomCenter,
                margin: EdgeInsets.only(bottom: 10.h),
                builder: DotSwiperPaginationBuilder(
                  activeColor: AppColors.primaryColor,
                  color: AppColors.primaryColor.withOpacity(0.3),
                  activeSize: 10.w,
                  size: 8.w,
                  space: 5.w,
                ),
              ),
              itemBuilder: (context, index) {
                return _buildOfferCard(provider.offers[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfferCard(OfferModel offer) {
    return GestureDetector(
      onTap: () {
        if (offer.id != null) {
          navigateTo(OfferDetailsScreen(
            offerId: offer.id!,
            offerName: offer.productName,
          ));
        }
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryColor.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24.r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: offer.imageUrl ?? "",
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  decoration:
                      BoxDecoration(gradient: AppColors.primaryGradient),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  decoration: BoxDecoration(gradient: AppColors.sunsetGradient),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.local_offer_rounded,
                            color: Colors.white, size: 50.sp),
                        verticalSpace(8),
                        Text(
                          'عرض حصري',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Gradient Overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.5),
                    ],
                    stops: const [0.5, 1.0],
                  ),
                ),
              ),
              // Discount Badge
              if (offer.discountPercentage != null)
                Positioned(
                  top: 14.h,
                  left: 14.w,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 12.w, vertical: 8.h),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          '-${offer.discountPercentage!.toStringAsFixed(0)}%',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              // Hot Badge
              Positioned(
                top: 14.h,
                right: 14.w,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        gradient: AppColors.sunsetGradient,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.bolt_rounded,
                              color: Colors.white, size: 16.sp),
                          horizontalSpace(4),
                          Text(
                            'عرض ساخن',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Product Name
              Positioned(
                bottom: 14.h,
                left: 14.w,
                right: 14.w,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 14.w, vertical: 10.h),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              offer.productName ?? 'عرض حصري',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          horizontalSpace(8),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: Colors.white,
                            size: 16.sp,
                          ),
                        ],
                      ),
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

  // ═══════════════════════════════════════════════════════════════
  // FEATURED PRODUCTS
  // ═══════════════════════════════════════════════════════════════

  Widget _buildFeaturedProducts(CustomerHomeProvider provider) {
    return Container(
      margin: EdgeInsets.only(top: 28.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            icon: Icons.auto_awesome_rounded,
            title: 'مقترح لك',
            gradient: AppColors.goldGradient,
            subtitle: 'منتجات مختارة بعناية',
          ),
          verticalSpace(16),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14.w,
                mainAxisSpacing: 14.h,
                childAspectRatio: 0.7,
              ),
              itemCount:
                  provider.products.length > 8 ? 8 : provider.products.length,
              itemBuilder: (context, index) {
                return _buildProductCard(provider.products[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(ProductModel product) {
    final hasDiscount =
        product.discountPercentage != null && product.discountPercentage! > 0;

    return GestureDetector(
      onTap: () => navigateTo(CustomerProductDetailsScreen(
        productId: product.id!,
        productName: product.name!,
      )),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(20.r)),
                    child: CachedNetworkImage(
                      imageUrl: product.productImages?.isNotEmpty == true
                          ? product.productImages!.first.imageUrl ?? ''
                          : '',
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      placeholder: (context, url) => Container(
                        color: AppColors.lightGrey,
                        child: Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primaryColor,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primaryColor.withOpacity(0.8),
                              AppColors.primaryColor,
                            ],
                          ),
                        ),
                        child: Icon(
                          Icons.shopping_bag_rounded,
                          color: Colors.white,
                          size: 40.sp,
                        ),
                      ),
                    ),
                  ),
                  // Discount Badge
                  if (hasDiscount)
                    Positioned(
                      top: 10.h,
                      right: 10.w,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          gradient: AppColors.sunsetGradient,
                          borderRadius: BorderRadius.circular(10.r),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accentRose.withOpacity(0.4),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Text(
                          '-${product.discountPercentage}%',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Info Section
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.all(12.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name ?? 'منتج',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkText,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    // Price Row
                    Row(
                      children: [
                        if (hasDiscount)
                          Text(
                            '${product.price}',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: AppColors.greyMedium,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        if (hasDiscount) horizontalSpace(6),
                        Expanded(
                          child: Text(
                            '${product.priceAfterDiscount ?? product.price} جنيه',
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // HELPER WIDGETS
  // ═══════════════════════════════════════════════════════════════

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required Gradient gradient,
    String? subtitle,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryColor.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 22.sp),
          ),
          horizontalSpace(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkText,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.greyColor,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String message,
  }) {
    return Container(
      padding: EdgeInsets.all(32.w),
      child: Center(
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.greyMedium.withOpacity(0.1),
                    AppColors.greyMedium.withOpacity(0.05),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 40.sp,
                color: AppColors.greyMedium,
              ),
            ),
            verticalSpace(12),
            Text(
              message,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.greyColor,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
