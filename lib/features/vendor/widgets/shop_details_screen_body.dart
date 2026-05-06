// ignore_for_file: deprecated_member_use

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconly/iconly.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/features/vendor/models/shop_model.dart';
import 'package:shebin_shop/features/super_admin/screens/add_product_screen.dart';
import 'package:shebin_shop/features/vendor/screens/edit_shop_screen.dart';
import 'package:shebin_shop/features/vendor/screens/product_details_screen.dart';
import 'package:shebin_shop/features/vendor/widgets/shop_status.dart';

/// ═══════════════════════════════════════════════════════════════
/// SHOP DETAILS SCREEN BODY - Modern Premium Design
/// ═══════════════════════════════════════════════════════════════

class ShopDetailsScreenBody extends StatefulWidget {
  final ShopModel shop;

  const ShopDetailsScreenBody({super.key, required this.shop});

  @override
  State<ShopDetailsScreenBody> createState() => _ShopDetailsScreenBodyState();
}

class _ShopDetailsScreenBodyState extends State<ShopDetailsScreenBody>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentTabIndex = 0;

  List<String> get shopCategories {
    return widget.shop.categories?.map((category) => category.name!).toList() ??
        [];
  }

  List<Products> getProductsForCategory(String categoryName) {
    final category = widget.shop.categories?.firstWhere(
      (cat) => cat.name == categoryName,
      orElse: () => SubCategories(),
    );
    return category?.products ?? [];
  }

  int get totalProducts {
    int total = 0;
    for (var category in widget.shop.categories ?? []) {
      if (category.products != null) {
        total = total + (category.products!.length as int);
      }
    }
    return total;
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: shopCategories.isNotEmpty ? shopCategories.length : 1,
      vsync: this,
    );
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          _currentTabIndex = _tabController.index;
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          // Main Content
          Column(
            children: [
              // Scrollable Header Area
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      _buildHeader(),
                      _buildStatsSection(),
                      if (shopCategories.isNotEmpty) _buildCategoryTabs(),
                      _buildProductsSection(),
                      verticalSpace(100),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Floating Add Button
          _buildFloatingButton(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32.r),
          bottomRight: Radius.circular(32.r),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top Bar
          Padding(
            padding: EdgeInsets.fromLTRB(
              16.w,
              MediaQuery.of(context).padding.top + 10.h,
              16.w,
              0,
            ),
            child: Row(
              children: [
                _buildHeaderButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: () => Navigator.pop(context),
                ),
                const Spacer(),
                _buildHeaderButton(
                  icon: IconlyLight.edit,
                  onTap: () => navigateTo(EditShopScreen(shop: widget.shop)),
                ),
              ],
            ),
          ),

          // Shop Info
          Padding(
            padding: EdgeInsets.all(20.w),
            child: Row(
              children: [
                // Shop Logo
                Container(
                  width: 85.w,
                  height: 85.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20.r),
                    child: CachedNetworkImage(
                      imageUrl: widget.shop.logoUrl ?? '',
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: AppColors.primaryColor.withOpacity(0.1),
                        child: Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primaryColor,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: AppColors.primaryColor.withOpacity(0.1),
                        child: Icon(
                          Icons.store_rounded,
                          size: 36.sp,
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ),
                  ),
                ),
                horizontalSpace(16),

                // Shop Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.shop.name ?? 'متجر',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      verticalSpace(6),
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline_rounded,
                            color: Colors.white.withOpacity(0.8),
                            size: 16.sp,
                          ),
                          horizontalSpace(6),
                          Text(
                            widget.shop.ownerName ?? '',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 13.sp,
                            ),
                          ),
                        ],
                      ),
                      verticalSpace(8),
                      _buildStatusBadge(),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Description
          if (widget.shop.description != null &&
              widget.shop.description!.isNotEmpty)
            Container(
              width: double.infinity,
              margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
              padding: EdgeInsets.all(14.w),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                ),
              ),
              child: Text(
                widget.shop.description!,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.95),
                  fontSize: 13.sp,
                  height: 1.5,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeaderButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44.w,
        height: 44.w,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: Colors.white.withOpacity(0.2),
          ),
        ),
        child: Icon(icon, color: Colors.white, size: 22.sp),
      ),
    );
  }

  Widget _buildStatusBadge() {
    Color color = getStatusColor(widget.shop.status ?? 'pending');
    String label = handleStatusName(widget.shop.status ?? 'pending');

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8.w,
            height: 8.w,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          horizontalSpace(6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection() {
    return Container(
      margin: EdgeInsets.all(16.w),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildStatItem(
            icon: Icons.inventory_2_rounded,
            value: totalProducts.toString(),
            label: 'منتجات',
            color: AppColors.primaryColor,
          ),
          _buildStatDivider(),
          _buildStatItem(
            icon: Icons.category_rounded,
            value: shopCategories.length.toString(),
            label: 'تصنيفات',
            color: AppColors.accentViolet,
          ),
          _buildStatDivider(),
          _buildStatItem(
            icon: Icons.visibility_rounded,
            value: '${widget.shop.visitCount ?? 0}',
            label: 'زيارات',
            color: AppColors.accentTeal,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: color, size: 22.sp),
          ),
          verticalSpace(10),
          Text(
            value,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.darkText,
            ),
          ),
          verticalSpace(2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              color: AppColors.greyColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatDivider() {
    return Container(
      width: 1,
      height: 60.h,
      color: AppColors.lightGrey,
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: List.generate(shopCategories.length, (index) {
            final category = shopCategories[index];
            final isSelected = _currentTabIndex == index;
            final productCount = getProductsForCategory(category).length;

            return GestureDetector(
              onTap: () {
                setState(() {
                  _currentTabIndex = index;
                  _tabController.animateTo(index);
                });
              },
              child: Container(
                margin: EdgeInsets.only(right: 8.w),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color:
                      isSelected ? AppColors.primaryColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(12.r),
                  border: isSelected
                      ? null
                      : Border.all(color: AppColors.lightGrey),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      category,
                      style: TextStyle(
                        color: isSelected ? Colors.white : AppColors.greyColor,
                        fontSize: 13.sp,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                    horizontalSpace(8),
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withOpacity(0.2)
                            : AppColors.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        '$productCount',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? Colors.white
                              : AppColors.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildProductsSection() {
    if (shopCategories.isEmpty) {
      return _buildEmptyState('');
    }

    final currentCategory = shopCategories[_currentTabIndex];
    final products = getProductsForCategory(currentCategory);

    if (products.isEmpty) {
      return _buildEmptyState(currentCategory);
    }

    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children:
            products.map((product) => _buildProductCard(product)).toList(),
      ),
    );
  }

  Widget _buildEmptyState(String category) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 60.h, horizontal: 40.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              size: 50.sp,
              color: AppColors.primaryColor,
            ),
          ),
          verticalSpace(24),
          Text(
            category.isNotEmpty
                ? 'لا توجد منتجات في "$category"'
                : 'لا توجد تصنيفات',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.darkText,
            ),
            textAlign: TextAlign.center,
          ),
          verticalSpace(8),
          Text(
            'اضغط على "إضافة منتج" لإضافة منتجات جديدة',
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.greyColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Products product) {
    final hasImage =
        product.productImages != null && product.productImages!.isNotEmpty;

    return GestureDetector(
      onTap: () => navigateTo(VendorProductDetailsScreen(
        productId: product.id!,
        productName: product.name!,
      )),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            // Product Image
            Container(
              width: 80.w,
              height: 80.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14.r),
                color: AppColors.lightGrey,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14.r),
                child: hasImage
                    ? CachedNetworkImage(
                        imageUrl: product.productImages!.first.imageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: AppColors.primaryColor.withOpacity(0.1),
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primaryColor,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) =>
                            _buildProductPlaceholder(),
                      )
                    : _buildProductPlaceholder(),
              ),
            ),
            horizontalSpace(14),

            // Product Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name ?? 'منتج',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkText,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (product.description != null &&
                      product.description!.isNotEmpty) ...[
                    verticalSpace(4),
                    Text(
                      product.description!,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.greyColor,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  verticalSpace(8),
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      '${product.price?.toStringAsFixed(0) ?? '0'} جنيه',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryColor,
                      ),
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
                color: AppColors.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.primaryColor,
                size: 16.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductPlaceholder() {
    return Container(
      color: AppColors.primaryColor.withOpacity(0.1),
      child: Icon(
        Icons.image_rounded,
        size: 28.sp,
        color: AppColors.primaryColor.withOpacity(0.5),
      ),
    );
  }

  Widget _buildFloatingButton() {
    return Positioned(
      bottom: 24.h,
      left: 16.w,
      right: 16.w,
      child: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryColor.withOpacity(0.35),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: () => navigateTo(AddProductScreen(shop: widget.shop)),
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
              Icon(Icons.add_rounded, size: 22.sp),
              horizontalSpace(8),
              Text(
                'إضافة منتج جديد',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
