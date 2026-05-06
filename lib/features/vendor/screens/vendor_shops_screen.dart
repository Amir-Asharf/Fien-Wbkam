// ignore_for_file: deprecated_member_use
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconly/iconly.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/core/methods/handle_request_view.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/methods/send_whatsapp_message.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/features/vendor/models/shop_model.dart';
import 'package:shebin_shop/features/vendor/provider/vendor_dashboard_provider.dart';
import 'package:shebin_shop/features/vendor/screens/add_shop_screen.dart';
import 'package:shebin_shop/features/vendor/screens/edit_shop_screen.dart';
import 'package:shebin_shop/features/vendor/screens/vendor_shop_details_screen.dart';
import 'package:shebin_shop/features/vendor/widgets/shop_status.dart';

/// ═══════════════════════════════════════════════════════════════
/// VENDOR SHOPS SCREEN - Modern Premium Design
/// ═══════════════════════════════════════════════════════════════

class VendorShopsScreen extends StatelessWidget {
  const VendorShopsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => VendorDashboardProvider()..getShops(),
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Consumer<VendorDashboardProvider>(
          builder: (context, provider, child) {
            return handleRequestView(
              statusRequest: provider.statusRequest,
              errorMessage: provider.errorMessage ?? 'هناك مشكله ما',
              refresh: () => provider.getShops(),
              body: _VendorShopsBody(provider: provider),
            );
          },
        ),
      ),
    );
  }
}

class _VendorShopsBody extends StatelessWidget {
  final VendorDashboardProvider provider;

  const _VendorShopsBody({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Header
            _buildSliverHeader(context),

            // Stats Bar
            SliverToBoxAdapter(
              child: _buildStatsBar(),
            ),

            // Shops List or Empty State
            if (provider.shops.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _buildEmptyState(),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 100.h),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      return _buildShopCard(context, provider.shops[index]);
                    },
                    childCount: provider.shops.length,
                  ),
                ),
              ),
          ],
        ),

        // Floating Add Button
        _buildFloatingButton(context),
      ],
    );
  }

  Widget _buildSliverHeader(BuildContext context) {
    return SliverToBoxAdapter(
      child: Container(
        padding: EdgeInsets.fromLTRB(
          20.w,
          MediaQuery.of(context).padding.top + 16.h,
          20.w,
          24.h,
        ),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(28.r),
            bottomRight: Radius.circular(28.r),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryColor.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Back button and title row
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 42.w,
                    height: 42.w,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                      ),
                    ),
                    child: Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                      size: 22.sp,
                    ),
                  ),
                ),
                horizontalSpace(14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'المتاجر',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      verticalSpace(2),
                      Text(
                        'إدارة متاجرك التجارية',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 13.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                // Refresh button
                GestureDetector(
                  onTap: () => provider.getShops(),
                  child: Container(
                    width: 42.w,
                    height: 42.w,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                      ),
                    ),
                    child: Icon(
                      Icons.refresh_rounded,
                      color: Colors.white,
                      size: 22.sp,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsBar() {
    int activeCount = provider.shops
        .where((s) => s.status?.toLowerCase() == 'approved')
        .length;
    int pendingCount = provider.shops
        .where((s) => s.status?.toLowerCase() == 'pending')
        .length;

    return Container(
      margin: EdgeInsets.all(20.w),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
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
            icon: Icons.store_rounded,
            value: provider.shops.length.toString(),
            label: 'إجمالي',
            color: AppColors.primaryColor,
          ),
          _buildStatDivider(),
          _buildStatItem(
            icon: Icons.check_circle_rounded,
            value: activeCount.toString(),
            label: 'نشط',
            color: AppColors.successColor,
          ),
          _buildStatDivider(),
          _buildStatItem(
            icon: Icons.pending_rounded,
            value: pendingCount.toString(),
            label: 'معلق',
            color: AppColors.warningColor,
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(icon, color: color, size: 18.sp),
          ),
          horizontalSpace(10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkText,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.sp,
                  color: AppColors.greyColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatDivider() {
    return Container(
      width: 1,
      height: 40.h,
      color: AppColors.lightGrey,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(40.w),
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
                Icons.store_mall_directory_rounded,
                size: 60.sp,
                color: AppColors.primaryColor,
              ),
            ),
            verticalSpace(24),
            Text(
              'لا يوجد متاجر',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.darkText,
              ),
            ),
            verticalSpace(8),
            Text(
              'ابدأ بإضافة متجرك الأول لعرض منتجاتك',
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

  Widget _buildShopCard(BuildContext context, ShopModel shop) {
    bool isPending = shop.status?.toLowerCase() == 'pending';
    bool isRejected = shop.status?.toLowerCase() == 'rejected';
    bool isDisabled = isPending || isRejected;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      child: Stack(
        children: [
          // Main Card
          GestureDetector(
            onTap: !isDisabled
                ? () => navigateTo(VendorShopDetailsScreen(shopId: shop.id!))
                : null,
            child: Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Row
                  Row(
                    children: [
                      // Shop Logo
                      Container(
                        width: 65.w,
                        height: 65.w,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14.r),
                          color: AppColors.lightGrey,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14.r),
                          child: CachedNetworkImage(
                            imageUrl: shop.logoUrl ?? '',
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
                                color: AppColors.primaryColor,
                                size: 28.sp,
                              ),
                            ),
                          ),
                        ),
                      ),
                      horizontalSpace(14),

                      // Shop Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              shop.name ?? 'متجر',
                              style: TextStyle(
                                fontSize: 17.sp,
                                fontWeight: FontWeight.bold,
                                color: isDisabled
                                    ? AppColors.greyColor
                                    : AppColors.darkText,
                              ),
                            ),
                            verticalSpace(4),
                            Row(
                              children: [
                                Icon(
                                  Icons.person_outline_rounded,
                                  size: 14.sp,
                                  color: AppColors.greyMedium,
                                ),
                                horizontalSpace(4),
                                Text(
                                  shop.ownerName ?? '',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: AppColors.greyMedium,
                                  ),
                                ),
                              ],
                            ),
                            verticalSpace(6),
                            // Status Badge
                            _buildStatusBadge(shop.status ?? 'pending'),
                          ],
                        ),
                      ),

                      // Action Buttons (only if not disabled)
                      if (!isDisabled)
                        Column(
                          children: [
                            _buildActionButton(
                              icon: Icons.edit_rounded,
                              color: AppColors.primaryColor,
                              onTap: () =>
                                  navigateTo(EditShopScreen(shop: shop)),
                            ),
                            verticalSpace(8),
                            _buildActionButton(
                              icon: Icons.delete_rounded,
                              color: AppColors.accentRose,
                              onTap: () => _showDeleteDialog(context, shop),
                            ),
                          ],
                        ),
                    ],
                  ),

                  verticalSpace(12),

                  // Description
                  if (shop.description != null && shop.description!.isNotEmpty)
                    Text(
                      shop.description!,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: AppColors.greyColor,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                  verticalSpace(12),

                  // Bottom Row - Category & Stats
                  Row(
                    children: [
                      // Category Badge
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.category_rounded,
                              size: 14.sp,
                              color: AppColors.primaryColor,
                            ),
                            horizontalSpace(6),
                            Text(
                              shop.mainCategoryName ?? 'غير محدد',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: AppColors.primaryColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Spacer(),

                      // Products count
                      if (shop.totalProducts != null)
                        _buildMiniStat(
                          Icons.inventory_2_rounded,
                          '${shop.totalProducts}',
                        ),

                      horizontalSpace(12),

                      // Views count
                      if (shop.visitCount != null)
                        _buildMiniStat(
                          Icons.visibility_rounded,
                          '${shop.visitCount}',
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Pending/Rejected Overlay
          if (isDisabled)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Icon(
                        isRejected ? Icons.cancel_rounded : IconlyBold.lock,
                        size: 32.sp,
                        color: isRejected
                            ? AppColors.accentRose
                            : AppColors.warningColor,
                      ),
                    ),
                    verticalSpace(12),
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 20.w, vertical: 10.h),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25.r),
                      ),
                      child: Text(
                        isRejected ? 'تم رفض المتجر' : 'في انتظار الموافقة',
                        style: TextStyle(
                          color: isRejected
                              ? AppColors.accentRose
                              : AppColors.warningColor,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (isRejected) ...[
                      verticalSpace(12),
                      GestureDetector(
                        onTap: () => sendWhatsappMessage(),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 16.w, vertical: 8.h),
                          decoration: BoxDecoration(
                            color: AppColors.successColor,
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.support_agent_rounded,
                                  color: Colors.white, size: 18.sp),
                              horizontalSpace(6),
                              Text(
                                'تواصل مع المسؤول',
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
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color = getStatusColor(status);
    String label = handleStatusName(status);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6.w,
            height: 6.w,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          horizontalSpace(6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36.w,
        height: 36.w,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Icon(icon, color: color, size: 18.sp),
      ),
    );
  }

  Widget _buildMiniStat(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, size: 14.sp, color: AppColors.greyMedium),
        horizontalSpace(4),
        Text(
          value,
          style: TextStyle(
            fontSize: 12.sp,
            color: AppColors.greyMedium,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  void _showDeleteDialog(BuildContext context, ShopModel shop) {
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
                'حذف المتجر',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkText,
                ),
              ),
              verticalSpace(10),
              Text(
                'هل أنت متأكد من حذف "${shop.name}"؟\nلا يمكن التراجع عن هذا الإجراء.',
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
                        provider.deleteShop(shopId: shop.id!);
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

  Widget _buildFloatingButton(BuildContext context) {
    return Positioned(
      bottom: 24.h,
      left: 20.w,
      right: 20.w,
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
          onPressed: () => navigateTo(AddShopScreen()),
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
              Icon(Icons.add_business_rounded, size: 22.sp),
              horizontalSpace(10),
              Text(
                'إضافة متجر جديد',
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
