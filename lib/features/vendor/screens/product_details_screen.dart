// ignore_for_file: deprecated_member_use

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconly/iconly.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/core/methods/handle_request_view.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/methods/status_request.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/features/vendor/provider/product_provider.dart';
import 'package:shebin_shop/features/vendor/screens/edit_product_screen.dart';

/// ═══════════════════════════════════════════════════════════════
/// VENDOR PRODUCT DETAILS SCREEN - Modern Premium Design
/// ═══════════════════════════════════════════════════════════════

class VendorProductDetailsScreen extends StatelessWidget {
  final int productId;
  final String productName;

  const VendorProductDetailsScreen({
    super.key,
    required this.productId,
    required this.productName,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ProductProvider()..getProductById(productId),
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Consumer<ProductProvider>(
          builder: (context, provider, child) {
            return handleRequestView(
              statusRequest: provider.statusRequest,
              errorMessage: provider.errorMessage ?? 'هناك مشكله ما',
              refresh: () => provider.getProductById(productId),
              body: _ProductDetailsBody(
                provider: provider,
                productId: productId,
                productName: productName,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ProductDetailsBody extends StatelessWidget {
  final ProductProvider provider;
  final int productId;
  final String productName;

  const _ProductDetailsBody({
    required this.provider,
    required this.productId,
    required this.productName,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: () => provider.getProductById(productId),
          color: AppColors.primaryColor,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Image Header
              _buildImageHeader(context),

              // Content
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Upload button if image selected
                    if (provider.selectedImage != null)
                      _buildUploadImageSection(),

                    // Product Info Card
                    _buildProductInfoCard(),

                    // Price Card
                    _buildPriceCard(),

                    // Description Card
                    _buildDescriptionCard(),

                    // Shop Info Card
                    if (provider.productModel?.shopName != null)
                      _buildShopInfoCard(),

                    // Category Card
                    _buildCategoryCard(),

                    // Bottom spacing for buttons
                    verticalSpace(100),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Bottom Action Buttons
        _buildBottomActions(context),
      ],
    );
  }

  Widget _buildImageHeader(BuildContext context) {
    final images = provider.productModel?.productImages ?? [];
    final hasImages = images.isNotEmpty && images.first.imageUrl != null;

    return SliverToBoxAdapter(
      child: Stack(
        children: [
          // Image Container
          Container(
            width: double.infinity,
            height: 320.h,
            decoration: BoxDecoration(
              color: AppColors.lightGrey,
            ),
            child: provider.selectedImage != null
                ? Image.file(
                    provider.selectedImage!,
                    fit: BoxFit.cover,
                  )
                : hasImages
                    ? CachedNetworkImage(
                        imageUrl: images.first.imageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => _buildImagePlaceholder(),
                        errorWidget: (context, url, error) =>
                            _buildImagePlaceholder(),
                      )
                    : _buildImagePlaceholder(),
          ),

          // Gradient Overlay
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
                    Colors.black.withOpacity(0.5),
                  ],
                ),
              ),
            ),
          ),

          // Top Row - Back & Camera
          Positioned(
            top: MediaQuery.of(context).padding.top + 10.h,
            left: 16.w,
            right: 16.w,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCircleButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: () => Navigator.pop(context),
                ),
                _buildCircleButton(
                  icon: Icons.camera_alt_rounded,
                  onTap: () => provider.pickImage(context),
                ),
              ],
            ),
          ),

          // Image Counter Badge (if multiple images)
          if (images.length > 1)
            Positioned(
              bottom: 16.h,
              right: 16.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  children: [
                    Icon(Icons.photo_library_rounded,
                        color: Colors.white, size: 16.sp),
                    horizontalSpace(6),
                    Text(
                      '${images.length}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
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

  Widget _buildCircleButton({
    required IconData icon,
    required VoidCallback onTap,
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
        child: Icon(icon, color: AppColors.darkText, size: 22.sp),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: AppColors.lightGrey,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.image_rounded,
              size: 60.sp,
              color: AppColors.greyMedium,
            ),
            verticalSpace(8),
            Text(
              'لا توجد صورة',
              style: TextStyle(
                color: AppColors.greyMedium,
                fontSize: 14.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadImageSection() {
    return Container(
      margin: EdgeInsets.all(16.w),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppColors.primaryColor.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: AppColors.primaryColor,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.cloud_upload_rounded,
              color: Colors.white,
              size: 24.sp,
            ),
          ),
          horizontalSpace(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'صورة جديدة جاهزة للرفع',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkText,
                  ),
                ),
                verticalSpace(2),
                Text(
                  'اضغط لرفع الصورة الجديدة',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.greyColor,
                  ),
                ),
              ],
            ),
          ),
          provider.updateImageStatus == StatusRequest.loading
              ? SizedBox(
                  width: 24.w,
                  height: 24.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primaryColor,
                  ),
                )
              : GestureDetector(
                  onTap: () => provider.updateProductImage(
                    imageId: provider.productModel!.productImages![0].id!,
                    imagePath: provider.selectedImage!.path,
                  ),
                  child: Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(
                      Icons.upload_rounded,
                      color: Colors.white,
                      size: 20.sp,
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildProductInfoCard() {
    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 0),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.inventory_2_rounded,
                  color: AppColors.primaryColor,
                  size: 22.sp,
                ),
              ),
              horizontalSpace(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'اسم المنتج',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.greyColor,
                      ),
                    ),
                    verticalSpace(4),
                    Text(
                      provider.productModel?.name ?? productName,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceCard() {
    final hasDiscount = provider.productModel?.discountPercentage != null &&
        provider.productModel!.discountPercentage! > 0;

    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 12.w, 16.w, 0),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Icon(
              Icons.attach_money_rounded,
              color: Colors.white,
              size: 28.sp,
            ),
          ),
          horizontalSpace(16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'السعر',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
                verticalSpace(4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      hasDiscount
                          ? '${provider.productModel?.priceAfterDiscount}'
                          : '${provider.productModel?.price ?? 0}',
                      style: TextStyle(
                        fontSize: 28.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    horizontalSpace(6),
                    Padding(
                      padding: EdgeInsets.only(bottom: 4.h),
                      child: Text(
                        'جنيه',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (hasDiscount)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                children: [
                  Text(
                    '${provider.productModel!.discountPercentage!.toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  Text(
                    'خصم',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard() {
    if (provider.productModel?.description == null ||
        provider.productModel!.description!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 12.w, 16.w, 0),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: AppColors.accentTeal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.description_rounded,
                  color: AppColors.accentTeal,
                  size: 22.sp,
                ),
              ),
              horizontalSpace(12),
              Text(
                'وصف المنتج',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkText,
                ),
              ),
            ],
          ),
          verticalSpace(16),
          Text(
            provider.productModel!.description!,
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.greyColor,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShopInfoCard() {
    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 12.w, 16.w, 0),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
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
          Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              color: AppColors.accentViolet.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: provider.productModel?.shopLogoUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(14.r),
                    child: CachedNetworkImage(
                      imageUrl: provider.productModel!.shopLogoUrl!,
                      fit: BoxFit.cover,
                      errorWidget: (context, url, error) => Icon(
                        Icons.store_rounded,
                        color: AppColors.accentViolet,
                        size: 24.sp,
                      ),
                    ),
                  )
                : Icon(
                    Icons.store_rounded,
                    color: AppColors.accentViolet,
                    size: 24.sp,
                  ),
          ),
          horizontalSpace(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'المتجر',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.greyColor,
                  ),
                ),
                verticalSpace(2),
                Text(
                  provider.productModel?.shopName ?? '',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkText,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios_rounded,
            color: AppColors.greyMedium,
            size: 18.sp,
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard() {
    if (provider.productModel?.categoryName == null) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 12.w, 16.w, 0),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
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
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColors.accentGold.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Icon(
              Icons.category_rounded,
              color: AppColors.accentGold,
              size: 22.sp,
            ),
          ),
          horizontalSpace(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'التصنيف',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.greyColor,
                  ),
                ),
                verticalSpace(2),
                Text(
                  provider.productModel!.categoryName!,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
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
          child: Row(
            children: [
              // Edit Button
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () => navigateTo(
                    EditProductScreen(product: provider.productModel!),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(IconlyLight.edit, size: 20.sp),
                      horizontalSpace(8),
                      Text(
                        'تعديل المنتج',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              horizontalSpace(12),

              // Delete Button
              provider.isLoading
                  ? Container(
                      width: 56.w,
                      height: 56.w,
                      decoration: BoxDecoration(
                        color: AppColors.accentRose.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Center(
                        child: SizedBox(
                          width: 24.w,
                          height: 24.w,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.accentRose,
                          ),
                        ),
                      ),
                    )
                  : GestureDetector(
                      onTap: () => _showDeleteDialog(context),
                      child: Container(
                        width: 56.w,
                        height: 56.w,
                        decoration: BoxDecoration(
                          color: AppColors.accentRose.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(
                            color: AppColors.accentRose.withOpacity(0.3),
                          ),
                        ),
                        child: Icon(
                          IconlyLight.delete,
                          color: AppColors.accentRose,
                          size: 24.sp,
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Container(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 70.w,
                height: 70.w,
                decoration: BoxDecoration(
                  color: AppColors.accentRose.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.delete_forever_rounded,
                  color: AppColors.accentRose,
                  size: 35.sp,
                ),
              ),
              verticalSpace(20),
              Text(
                'حذف المنتج',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkText,
                ),
              ),
              verticalSpace(10),
              Text(
                'هل أنت متأكد من حذف "${provider.productModel?.name}"؟\nلا يمكن التراجع عن هذا الإجراء.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.greyColor,
                  height: 1.5,
                ),
              ),
              verticalSpace(24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          side: BorderSide(color: AppColors.lightGrey),
                        ),
                      ),
                      child: Text(
                        'إلغاء',
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: AppColors.greyColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  horizontalSpace(12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        provider.deleteProduct(productId: productId);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentRose,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'حذف',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
