// ignore_for_file: deprecated_member_use

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/constants/show_message.dart';
import 'package:shebin_shop/core/methods/check_if_is_login.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/methods/send_whatsapp_message.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/widgets/main_button.dart';
import 'package:shebin_shop/features/auth/screens/login_screen.dart';
import 'package:shebin_shop/features/customer/screens/checkout_screen.dart';
import 'package:shebin_shop/features/notifications/notifications_provider.dart';
import 'package:shebin_shop/features/customer/providers/customer_products_provider.dart';
import 'package:shebin_shop/core/methods/handle_request_view.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/features/vendor/models/product_model.dart';
import 'package:shebin_shop/features/vendor/provider/product_provider.dart';

/// ═══════════════════════════════════════════════════════════════
/// CUSTOMER PRODUCT DETAILS - Vibrant Orange Edition
/// ═══════════════════════════════════════════════════════════════

class CustomerProductDetailsScreen extends StatelessWidget {
  final int productId;
  final String productName;

  const CustomerProductDetailsScreen({
    super.key,
    required this.productId,
    required this.productName,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ProductProvider()..getProductById(productId),
      child: Scaffold(
        backgroundColor: AppColors.lightWhite,
        body: Consumer<ProductProvider>(
          builder: (context, provider, child) {
            return handleRequestView(
              statusRequest: provider.statusRequest,
              errorMessage: provider.errorMessage ?? 'حدث خطأ ما',
              refresh: () => provider.getProductById(productId),
              body: ProductDetailsBody(
                product: provider.productModel ?? ProductModel(),
              ),
            );
          },
        ),
      ),
    );
  }
}

class ProductDetailsBody extends StatefulWidget {
  final ProductModel product;

  const ProductDetailsBody({super.key, required this.product});

  @override
  State<ProductDetailsBody> createState() => _ProductDetailsBodyState();
}

class _ProductDetailsBodyState extends State<ProductDetailsBody> {
  late ScrollController _scrollController;
  late PageController _pageController;

  bool _showAppBar = false;
  int _currentImageIndex = 0;
  int quantity = 1;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_scrollListener);
    _pageController = PageController();
  }

  void _scrollListener() {
    final showAppBar = _scrollController.offset > 300;
    if (showAppBar != _showAppBar) {
      setState(() => _showAppBar = showAppBar);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value:
          _showAppBar ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      child: ChangeNotifierProvider(
        create: (context) => CustomerProductsProvider(),
        child: Scaffold(
          backgroundColor: AppColors.lightWhite,
          body: Stack(
            children: [
              CustomScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // Full Screen Image Slider
                  _buildImageSlider(),

                  // Content Body
                  SliverToBoxAdapter(
                    child: Transform.translate(
                      offset: Offset(0, -24.h), // Negative offset for overlap
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.lightWhite,
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(32.r)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, -5),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Drag Handle
                            Center(
                              child: Container(
                                margin: EdgeInsets.only(top: 12.h, bottom: 8.h),
                                width: 48.w,
                                height: 4.h,
                                decoration: BoxDecoration(
                                  color: AppColors.greyMedium.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(2.r),
                                ),
                              ),
                            ),

                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24.w),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Header: Title & Rating
                                  _buildHeader(),

                                  verticalSpace(20),

                                  // Price Card
                                  _buildPriceCard(),

                                  verticalSpace(24),

                                  // Description
                                  Text(
                                    "الوصف",
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.darkText,
                                    ),
                                  ),
                                  verticalSpace(8),
                                  Text(
                                    widget.product.description ??
                                        "لا يوجد وصف متاح",
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: AppColors.greyColor,
                                      height: 1.6,
                                    ),
                                  ),

                                  verticalSpace(24),
                                  _buildDivider(),
                                  verticalSpace(24),

                                  // Shop Card
                                  _buildShopCard(),

                                  verticalSpace(24),
                                  // Contact
                                  _buildContactSection(),

                                  verticalSpace(120), // Padding for bottom bar
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Custom Floating AppBar
              _buildFloatingAppBar(),

              // Bottom Action Bar
              Align(
                alignment: Alignment.bottomCenter,
                child: _buildBottomActions(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // WIDGETS
  // ═══════════════════════════════════════════════════════════════

  Widget _buildImageSlider() {
    final images = widget.product.productImages ?? [];
    return SliverAppBar(
      expandedHeight: 450.h,
      backgroundColor: AppColors.lightWhite,
      pinned: true,
      stretch: true,
      leading: SizedBox(), // Custom back button used in floating app bar
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            images.isEmpty
                ? Container(
                    color: AppColors.lightGrey,
                    child: Icon(Icons.image, size: 64.sp, color: Colors.white),
                  )
                : PageView.builder(
                    controller: _pageController,
                    itemCount: images.length,
                    onPageChanged: (index) {
                      setState(() => _currentImageIndex = index);
                    },
                    itemBuilder: (context, index) {
                      return CachedNetworkImage(
                        imageUrl: images[index].imageUrl ?? '',
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: AppColors.primarySurface,
                          child: Center(
                            child: CircularProgressIndicator(
                                color: AppColors.primaryColor),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: AppColors.lightGrey,
                          child: Icon(Icons.broken_image, color: Colors.grey),
                        ),
                      );
                    },
                  ),

            // Gradient Overlay for visibility
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 100.h,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.4),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // Pagination Dots
            if (images.length > 1)
              Positioned(
                bottom: 40.h,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(images.length, (index) {
                    return AnimatedContainer(
                      duration: Duration(milliseconds: 300),
                      margin: EdgeInsets.symmetric(horizontal: 4.w),
                      width: _currentImageIndex == index ? 24.w : 8.w,
                      height: 8.h,
                      decoration: BoxDecoration(
                        color: _currentImageIndex == index
                            ? AppColors.primaryColor
                            : Colors.white.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    );
                  }),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingAppBar() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.fromLTRB(
            16.w, MediaQuery.of(context).padding.top + 8.h, 16.w, 12.h),
        decoration: BoxDecoration(
          color: _showAppBar ? Colors.white : Colors.transparent,
          boxShadow: _showAppBar
              ? [BoxShadow(color: Colors.black12, blurRadius: 8)]
              : [],
        ),
        child: Row(
          children: [
            _buildCircleBtn(
              icon: Icons.arrow_back_rounded,
              onTap: () => Navigator.pop(context),
              isDark: !_showAppBar,
            ),
            Spacer(),
            if (_showAppBar)
              Expanded(
                flex: 4,
                child: Text(
                  widget.product.name ?? '',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            Spacer(),
            _buildCircleBtn(
              icon: Icons.share_rounded,
              onTap: () {},
              isDark: !_showAppBar,
            ),
            horizontalSpace(12),
            _buildCircleBtn(
              icon: Icons.favorite_border_rounded,
              onTap: () {},
              isDark: !_showAppBar,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircleBtn({
    required IconData icon,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          color: isDark
              ? Colors.black.withOpacity(0.2)
              : AppColors.backgroundColor,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: isDark ? Colors.white : AppColors.darkText,
          size: 20.sp,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                widget.product.categoryName ?? 'عام',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryColor,
                ),
              ),
            ),
            // Rating
            Row(
              children: [
                Icon(Icons.star_rounded,
                    color: AppColors.starColor, size: 20.sp),
                horizontalSpace(4),
                Text(
                  "4.8",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.sp,
                    color: AppColors.darkText,
                  ),
                ),
                Text(
                  " (102 تقييم)",
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.greyMedium,
                  ),
                ),
              ],
            ),
          ],
        ),
        verticalSpace(12),
        Text(
          widget.product.name ?? "منتج بدون اسم",
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.darkText,
            height: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _buildPriceCard() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryShadow.withOpacity(0.1),
            blurRadius: 20,
            offset: Offset(0, 5),
          ),
        ],
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "السعر النهائي",
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.greyMedium,
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "${widget.product.price?.toStringAsFixed(0) ?? '0'}",
                    style: TextStyle(
                      fontSize: 32.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryColor,
                      height: 1,
                    ),
                  ),
                  horizontalSpace(4),
                  Padding(
                    padding: EdgeInsets.only(bottom: 6.h),
                    child: Text(
                      "ج.م",
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Discount Badge or Status
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.local_offer_rounded,
              color: AppColors.primaryColor,
              size: 24.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShopCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.lightGrey,
              image: DecorationImage(
                image: CachedNetworkImageProvider(
                    widget.product.shopLogoUrl ?? ''),
                fit: BoxFit.cover,
                onError: (_, __) {},
              ),
            ),
            child: widget.product.shopLogoUrl == null
                ? Icon(Icons.store, color: AppColors.greyMedium)
                : null,
          ),
          horizontalSpace(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.product.shopName ?? 'المتجر',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkText,
                  ),
                ),
                Text(
                  '${widget.product.shopOwner ?? 'المالك'}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.greyMedium,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios_rounded,
              size: 16.sp, color: AppColors.greyMedium),
        ],
      ),
    );
  }

  Widget _buildContactSection() {
    return Row(
      children: [
        Expanded(
          child: _buildActionButton(
            icon: Icons.phone_rounded,
            label: "اتصال",
            color: Color(0xFF00C853),
            onTap: () async {
              final number = widget.product.phoneNumber ?? '+201067210792';
              await FlutterPhoneDirectCaller.callNumber(number);
            },
          ),
        ),
        horizontalSpace(16),
        Expanded(
          child: _buildActionButton(
            icon: Icons.chat_bubble_rounded,
            label: "واتساب",
            color: Color(0xFF25D366), // WhatsApp color
            onTap: () => sendWhatsappMessage(),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 14.h),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 20.sp),
              horizontalSpace(8),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 14.sp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 24.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // Quantity
              Container(
                decoration: BoxDecoration(
                  color: AppColors.backgroundColor,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        if (quantity > 1) setState(() => quantity--);
                      },
                      icon: Icon(Icons.remove, size: 20.sp),
                      constraints: BoxConstraints(),
                      padding: EdgeInsets.all(8.w),
                    ),
                    Text(
                      "$quantity",
                      style: TextStyle(
                          fontSize: 16.sp, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() => quantity++);
                      },
                      icon: Icon(Icons.add,
                          size: 20.sp, color: AppColors.primaryColor),
                      constraints: BoxConstraints(),
                      padding: EdgeInsets.all(8.w),
                    ),
                  ],
                ),
              ),
              horizontalSpace(16),
              // Add to Cart
              Expanded(
                child: Consumer<CustomerProductsProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading) {
                      return Center(
                          child: CircularProgressIndicator(
                              color: AppColors.primaryColor));
                    }
                    return MainButton(
                      title: "أضف للسلة",
                      onPressed: () async {
                        if (checkIsLogin()) {
                          await provider.addProductToCart(
                              widget.product, quantity);
                          if (context.mounted) {
                            Provider.of<NotificationsProvider>(context,
                                    listen: false)
                                .getUnreadNotificationsCount();
                          }
                        } else {
                          showErrorToast("يجب تسجيل الدخول أولاً");
                          navigateTo(LoginScreen());
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          ),
          verticalSpace(12),
          // Buy Now
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                if (checkIsLogin()) {
                  navigateTo(CheckoutScreen(productModel: widget.product));
                } else {
                  showErrorToast("يجب تسجيل الدخول أولاً");
                  navigateTo(LoginScreen());
                }
              },
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.primaryColor),
                padding: EdgeInsets.symmetric(vertical: 14.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                "شراء الآن",
                style: TextStyle(
                  color: AppColors.primaryColor,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() => Divider(color: AppColors.borderColor, thickness: 1);
}
