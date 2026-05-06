// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconly/iconly.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/core/methods/handle_request_view.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/core/widgets/custom_loading_widget.dart';
import 'package:shebin_shop/features/super_admin/providers/admin_shops_provider.dart';
import 'package:shebin_shop/features/vendor/models/shop_model.dart';

/// ═══════════════════════════════════════════════════════════════
/// ADMIN SHOPS SCREEN - Premium Modern Design
/// Features: Custom tabs, beautiful shop cards, status badges
/// ═══════════════════════════════════════════════════════════════

class AdminShopsScreen extends StatelessWidget {
  const AdminShopsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AdminShopsProvider()..getShops(),
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          backgroundColor: AppColors.backgroundColor,
          appBar: _buildAppBar(),
          body: Consumer<AdminShopsProvider>(
            builder: (context, provider, child) {
              return handleRequestView(
                statusRequest: provider.statusRequest,
                refresh: () => provider.getShops(),
                errorMessage: provider.errorMessage ?? "حدث خطأ ما",
                body: provider.isLoading
                    ? CustomLoadingWidget()
                    : TabBarView(
                        children: [
                          _buildShopsList(
                              context, provider.pendingShops, 'pending'),
                          _buildShopsList(
                              context, provider.approvedShops, 'approved'),
                          _buildShopsList(
                              context, provider.rejectedShops, 'rejected'),
                        ],
                      ),
              );
            },
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: AppColors.primaryColor,
      foregroundColor: Colors.white,
      title: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              Icons.store_rounded,
              color: Colors.white,
              size: 20.sp,
            ),
          ),
          horizontalSpace(12),
          Text(
            'إدارة المحلات',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      bottom: TabBar(
        indicatorColor: Colors.white,
        indicatorWeight: 3,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white.withOpacity(0.6),
        labelStyle: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 13.sp,
        ),
        unselectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 12.sp,
        ),
        tabs: [
          Tab(
            icon: Icon(Icons.pending_actions_rounded, size: 22.sp),
            text: 'قيد الانتظار',
          ),
          Tab(
            icon: Icon(Icons.check_circle_rounded, size: 22.sp),
            text: 'مقبولة',
          ),
          Tab(
            icon: Icon(Icons.cancel_rounded, size: 22.sp),
            text: 'مرفوضة',
          ),
        ],
      ),
    );
  }

  Widget _buildShopsList(
      BuildContext context, List<ShopModel> shops, String status) {
    return Consumer<AdminShopsProvider>(
      builder: (context, provider, child) {
        return RefreshIndicator(
          onRefresh: () async {
            await provider.getShops();
          },
          color: AppColors.primaryColor,
          child: shops.isEmpty
              ? _buildEmptyState(context, status)
              : ListView.builder(
                  padding: EdgeInsets.all(16.w),
                  itemCount: shops.length,
                  itemBuilder: (context, index) {
                    return _buildShopCard(
                      shops[index],
                      status,
                      () => provider.acceptShop(shops[index].id!),
                      () => provider.rejectShop(shops[index].id!),
                    );
                  },
                ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, String status) {
    return ListView(
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(24.w),
                  decoration: BoxDecoration(
                    color: _getStatusColor(status).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getStatusIcon(status),
                    size: 56.sp,
                    color: _getStatusColor(status),
                  ),
                ),
                verticalSpace(20),
                Text(
                  _getEmptyMessage(status),
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkText,
                  ),
                ),
                verticalSpace(8),
                Text(
                  'اسحب للأسفل للتحديث',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.greyColor,
                  ),
                ),
                verticalSpace(16),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.greyColor,
                  size: 28.sp,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildShopCard(
    ShopModel shop,
    String status,
    void Function()? onAccept,
    void Function()? onReject,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header with Logo and Status
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              children: [
                // Shop Logo
                _buildShopLogo(shop),
                horizontalSpace(14),
                // Shop Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shop.name ?? 'اسم غير محدد',
                        style: TextStyle(
                          fontSize: 17.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkText,
                        ),
                      ),
                      verticalSpace(4),
                      Row(
                        children: [
                          Icon(
                            IconlyLight.profile,
                            size: 14.sp,
                            color: AppColors.greyColor,
                          ),
                          horizontalSpace(4),
                          Expanded(
                            child: Text(
                              shop.ownerName ?? 'غير محدد',
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: AppColors.greyColor,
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
                // Status Badge
                _buildStatusBadge(status),
              ],
            ),
          ),

          // Divider
          Container(
            height: 1,
            color: AppColors.borderColor,
          ),

          // Shop Details
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Description
                if (shop.description != null &&
                    shop.description!.isNotEmpty) ...[
                  Text(
                    shop.description!,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: AppColors.greyColor,
                      height: 1.5,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  verticalSpace(12),
                ],

                // Stats Row
                Row(
                  children: [
                    _buildStatItem(
                      icon: IconlyBold.bag_2,
                      value: '${shop.totalProducts ?? 0}',
                      label: 'منتج',
                      color: AppColors.accentTeal,
                    ),
                    horizontalSpace(16),
                    if (shop.phoneNumber != null) ...[
                      _buildContactItem(
                        icon: Icons.phone_rounded,
                        value: shop.phoneNumber!,
                        color: AppColors.infoColor,
                      ),
                    ],
                    if (shop.whatsappNumber != null) ...[
                      horizontalSpace(12),
                      _buildContactItem(
                        icon: Icons.chat_rounded,
                        value: shop.whatsappNumber!,
                        color: AppColors.successColor,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // Action Buttons
          if (status == 'pending' ||
              status == 'approved' ||
              status == 'rejected')
            _buildActionButtons(status, onAccept, onReject),
        ],
      ),
    );
  }

  Widget _buildShopLogo(ShopModel shop) {
    return Container(
      width: 60.w,
      height: 60.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14.r),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryColor.withOpacity(0.1),
            AppColors.primaryColor.withOpacity(0.05),
          ],
        ),
        border: Border.all(
          color: AppColors.borderColor,
          width: 1,
        ),
      ),
      child: shop.logoUrl != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(14.r),
              child: Image.network(
                shop.logoUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.store_rounded,
                    size: 28.sp,
                    color: AppColors.primaryColor,
                  );
                },
              ),
            )
          : Icon(
              Icons.store_rounded,
              size: 28.sp,
              color: AppColors.primaryColor,
            ),
    );
  }

  Widget _buildStatusBadge(String status) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: _getStatusColor(status).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6.w,
            height: 6.w,
            decoration: BoxDecoration(
              color: _getStatusColor(status),
              shape: BoxShape.circle,
            ),
          ),
          horizontalSpace(6),
          Text(
            _getStatusText(status),
            style: TextStyle(
              color: _getStatusColor(status),
              fontSize: 11.sp,
              fontWeight: FontWeight.bold,
            ),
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
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16.sp),
          horizontalSpace(6),
          Text(
            '$value $label',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactItem({
    required IconData icon,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, color: color, size: 14.sp),
          horizontalSpace(4),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 11.sp,
                color: AppColors.greyColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
    String status,
    void Function()? onAccept,
    void Function()? onReject,
  ) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.w),
      child: Row(
        children: [
          if (status == 'pending' || status == 'rejected') ...[
            Expanded(
              child: _buildActionButton(
                onPressed: onAccept,
                label: status == 'rejected' ? 'إعادة قبول' : 'قبول',
                icon: Icons.check_rounded,
                color: AppColors.successColor,
                isOutlined: false,
              ),
            ),
          ],
          if (status == 'pending') horizontalSpace(12),
          if (status == 'pending' || status == 'approved') ...[
            Expanded(
              child: _buildActionButton(
                onPressed: onReject,
                label: 'رفض',
                icon: Icons.close_rounded,
                color: AppColors.accentRose,
                isOutlined: status == 'pending',
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required void Function()? onPressed,
    required String label,
    required IconData icon,
    required Color color,
    required bool isOutlined,
  }) {
    if (isOutlined) {
      return OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18.sp),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color, width: 1.5),
          padding: EdgeInsets.symmetric(vertical: 12.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      );
    }

    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18.sp),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: EdgeInsets.symmetric(vertical: 12.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.pending_actions_rounded;
      case 'approved':
        return Icons.check_circle_rounded;
      case 'rejected':
        return Icons.cancel_rounded;
      default:
        return Icons.store_rounded;
    }
  }

  String _getEmptyMessage(String status) {
    switch (status) {
      case 'pending':
        return 'لا توجد محلات قيد الانتظار';
      case 'approved':
        return 'لا توجد محلات مقبولة';
      case 'rejected':
        return 'لا توجد محلات مرفوضة';
      default:
        return 'لا توجد محلات';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppColors.warningColor;
      case 'approved':
        return AppColors.successColor;
      case 'rejected':
        return AppColors.accentRose;
      default:
        return AppColors.greyColor;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return 'انتظار';
      case 'approved':
        return 'مقبول';
      case 'rejected':
        return 'مرفوض';
      default:
        return 'غير محدد';
    }
  }
}
