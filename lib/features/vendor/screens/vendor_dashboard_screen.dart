// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconly/iconly.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/constants/cache_helper.dart';
import 'package:shebin_shop/core/methods/handle_request_view.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/methods/status_request.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/features/customer/models/order_modeld.dart';
import 'package:shebin_shop/features/notifications/notifications_provider.dart';
import 'package:shebin_shop/features/notifications/notifications_screen.dart';
import 'package:shebin_shop/features/auth/screens/login_screen.dart';
import 'package:shebin_shop/features/vendor/provider/vendor_dashboard_provider.dart';
import 'package:shebin_shop/features/vendor/screens/vendor_shops_screen.dart';
import 'package:shebin_shop/features/customer/screens/customer_edit_profile_screen.dart';
import '../../chat/conversations_list_screen.dart';
import 'package:shebin_shop/main.dart';

/// ═══════════════════════════════════════════════════════════════
/// VENDOR DASHBOARD - Modern Premium Design
/// ═══════════════════════════════════════════════════════════════

class VendorDashboardScreen extends StatelessWidget {
  const VendorDashboardScreen({super.key});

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
              errorMessage: provider.errorMessage ?? '',
              refresh: () => provider.getShops(),
              body: _VendorDashboardBody(provider: provider),
            );
          },
        ),
      ),
    );
  }
}

class _VendorDashboardBody extends StatelessWidget {
  final VendorDashboardProvider provider;

  const _VendorDashboardBody({required this.provider});

  @override
  Widget build(BuildContext context) {
    // Trigger order fetching after shops are loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (provider.shops.isNotEmpty &&
          provider.ordersStatusRequest == StatusRequest.initial) {
        provider.getOrdersForAllShops();
      }
    });

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // Premium Header
        _buildSliverHeader(context),

        // Stats Section
        SliverToBoxAdapter(
          child: _buildStatsSection(),
        ),

        // Orders Section Title
        SliverToBoxAdapter(
          child: _buildSectionTitle('الطلبات'),
        ),

        // Orders Section
        SliverToBoxAdapter(
          child: _buildOrdersSection(context),
        ),

        // Quick Actions Title
        SliverToBoxAdapter(
          child: _buildSectionTitle('الإجراءات السريعة'),
        ),

        // Management Cards
        SliverToBoxAdapter(
          child: _buildManagementSection(context),
        ),

        // Bottom Spacing
        SliverToBoxAdapter(
          child: verticalSpace(30),
        ),
      ],
    );
  }

  Widget _buildSliverHeader(BuildContext context) {
    return SliverToBoxAdapter(
      child: Container(
        padding: EdgeInsets.fromLTRB(
            20.w, MediaQuery.of(context).padding.top + 20.h, 20.w, 30.h),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Greeting
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getGreeting(),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14.sp,
                      ),
                    ),
                    verticalSpace(4),
                    Text(
                      'لوحة تحكم التاجر',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                // Notification Button
                Consumer<NotificationsProvider>(
                  builder: (context, notifProvider, _) {
                    return _buildHeaderButton(
                      icon: IconlyBold.notification,
                      badgeCount: notifProvider.unreadNotificationsCount,
                      onTap: () => navigateTo(NotificationsScreen()),
                    );
                  },
                ),
              ],
            ),

            verticalSpace(24),

            // Vendor Info Card
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  // Avatar
                  Container(
                    width: 50.w,
                    height: 50.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Icon(
                      IconlyBold.profile,
                      color: AppColors.primaryColor,
                      size: 26.sp,
                    ),
                  ),
                  horizontalSpace(14),

                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          CacheHelper().getDataString(key: "userName") ??
                              'التاجر',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        verticalSpace(4),
                        Row(
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              color: Colors.greenAccent,
                              size: 14.sp,
                            ),
                            horizontalSpace(4),
                            Text(
                              'حساب تاجر موثق',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Shops count badge
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.store_rounded,
                          color: AppColors.primaryColor,
                          size: 16.sp,
                        ),
                        horizontalSpace(6),
                        Text(
                          '${provider.shops.length}',
                          style: TextStyle(
                            color: AppColors.primaryColor,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderButton({
    required IconData icon,
    required int badgeCount,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48.w,
        height: 48.w,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: Colors.white.withOpacity(0.2),
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Center(
              child: Icon(
                icon,
                color: Colors.white,
                size: 24.sp,
              ),
            ),
            if (badgeCount > 0)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: AppColors.accentRose,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Text(
                    badgeCount > 9 ? '9+' : badgeCount.toString(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    return Padding(
      padding: EdgeInsets.all(20.w),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              icon: Icons.store_rounded,
              title: 'المحلات',
              value: provider.shops.length.toString(),
              color: AppColors.primaryColor,
              gradient: AppColors.primaryGradient,
            ),
          ),
          horizontalSpace(12),
          Expanded(
            child: _buildStatCard(
              icon: Icons.inventory_2_rounded,
              title: 'المنتجات',
              value: _getTotalProducts().toString(),
              color: AppColors.accentTeal,
              gradient: AppColors.oceanGradient,
            ),
          ),
          horizontalSpace(12),
          Expanded(
            child: _buildStatCard(
              icon: Icons.trending_up_rounded,
              title: 'الحالة',
              value: 'نشط',
              color: AppColors.successColor,
              gradient: AppColors.successGradient,
            ),
          ),
        ],
      ),
    );
  }

  int _getTotalProducts() {
    int total = 0;
    for (var shop in provider.shops) {
      total += shop.totalProducts ?? 0;
    }
    return total;
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required Gradient gradient,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: Colors.white, size: 22.sp),
          ),
          verticalSpace(12),
          Text(
            value,
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.darkText,
            ),
          ),
          verticalSpace(4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12.sp,
              color: AppColors.greyColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          Container(
            width: 4.w,
            height: 20.h,
            decoration: BoxDecoration(
              color: AppColors.primaryColor,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          horizontalSpace(10),
          Text(
            title,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.darkText,
            ),
          ),
        ],
      ),
    );
  }

  /// Orders Section with status filter tabs and orders list
  Widget _buildOrdersSection(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(20.w),
      child: Column(
        children: [
          // Status Filter Tabs
          _buildOrderStatusTabs(),
          verticalSpace(16),

          // Orders List
          _buildOrdersList(),
        ],
      ),
    );
  }

  Widget _buildOrderStatusTabs() {
    return Container(
      height: 45.h,
      decoration: BoxDecoration(
        color: AppColors.lightGrey.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          _buildStatusTab(0, 'قيد الانتظار', Icons.hourglass_empty_rounded),
          _buildStatusTab(1, 'مقبول', Icons.check_circle_outline),
          _buildStatusTab(2, 'مرفوض', Icons.cancel_outlined),
          _buildStatusTab(3, 'مستلم', Icons.done_all_rounded),
        ],
      ),
    );
  }

  Widget _buildStatusTab(int status, String label, IconData icon) {
    final isSelected = provider.selectedOrderStatus == status;
    return Expanded(
      child: GestureDetector(
        onTap: () => provider.changeOrderStatusFilter(status),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(10.r),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primaryColor.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 14.sp,
                  color: isSelected ? Colors.white : AppColors.greyColor,
                ),
                horizontalSpace(4),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected ? Colors.white : AppColors.greyColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrdersList() {
    if (provider.ordersStatusRequest == StatusRequest.loading) {
      return Container(
        height: 150.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: CircularProgressIndicator(
            color: AppColors.primaryColor,
            strokeWidth: 2,
          ),
        ),
      );
    }

    if (provider.allOrders.isEmpty) {
      return Container(
        padding: EdgeInsets.all(32.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 70.w,
              height: 70.w,
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt_long_outlined,
                color: AppColors.primaryColor,
                size: 35.sp,
              ),
            ),
            verticalSpace(16),
            Text(
              'لا توجد طلبات',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.darkText,
              ),
            ),
            verticalSpace(8),
            Text(
              'لا توجد طلبات ${provider.getOrderStatusLabel(provider.selectedOrderStatus)} حالياً',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.sp,
                color: AppColors.greyColor,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: provider.allOrders
          .take(5) // Show only the first 5 orders
          .map((order) => _buildOrderCard(order))
          .toList(),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    Color statusColor;
    IconData statusIcon;

    switch (provider.selectedOrderStatus) {
      case 0:
        statusColor = Colors.orange;
        statusIcon = Icons.hourglass_empty_rounded;
        break;
      case 1:
        statusColor = AppColors.successColor;
        statusIcon = Icons.check_circle_outline;
        break;
      case 2:
        statusColor = AppColors.accentRose;
        statusIcon = Icons.cancel_outlined;
        break;
      case 3:
        statusColor = AppColors.accentTeal;
        statusIcon = Icons.done_all_rounded;
        break;
      default:
        statusColor = AppColors.greyColor;
        statusIcon = Icons.help_outline;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16.r),
          onTap: () => _showOrderDetailsDialog(order),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8.w),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Icon(
                            statusIcon,
                            color: statusColor,
                            size: 20.sp,
                          ),
                        ),
                        horizontalSpace(12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'طلب #${order.id ?? 0}',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkText,
                              ),
                            ),
                            verticalSpace(2),
                            Text(
                              _formatDate(order.orderDate),
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: AppColors.greyColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        provider
                            .getOrderStatusLabel(provider.selectedOrderStatus),
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),

                verticalSpace(12),
                Divider(color: AppColors.lightGrey, height: 1),
                verticalSpace(12),

                // Customer Info
                Row(
                  children: [
                    Icon(
                      IconlyLight.profile,
                      color: AppColors.greyColor,
                      size: 16.sp,
                    ),
                    horizontalSpace(8),
                    Expanded(
                      child: Text(
                        order.shippingAddress != null
                            ? '${order.shippingAddress!.firstName ?? ''} ${order.shippingAddress!.lastName ?? ''}'
                            : order.buyerEmail ?? 'عميل',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.darkText,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                verticalSpace(8),

                // Items Count and Total
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.shopping_bag_outlined,
                          color: AppColors.greyColor,
                          size: 16.sp,
                        ),
                        horizontalSpace(6),
                        Text(
                          '${order.orderItems?.length ?? 0} منتجات',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppColors.greyColor,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${order.total?.toStringAsFixed(2) ?? '0.00'} جنيه',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ],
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
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  void _showOrderDetailsDialog(OrderModel order) {
    showModalBottomSheet(
      context: navigatorKey.currentContext!,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              margin: EdgeInsets.only(top: 12.h),
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.lightGrey,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            verticalSpace(16),

            // Header
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'تفاصيل الطلب #${order.id ?? 0}',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkText,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, color: AppColors.greyColor),
                  ),
                ],
              ),
            ),

            Divider(color: AppColors.lightGrey),

            // Order Details
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Customer Info Card
                    _buildDetailSection(
                      title: 'معلومات العميل',
                      icon: IconlyBold.profile,
                      children: [
                        _buildDetailRow(
                            'البريد', order.buyerEmail ?? 'غير متوفر'),
                        if (order.shippingAddress != null) ...[
                          _buildDetailRow(
                            'الاسم',
                            '${order.shippingAddress!.firstName ?? ''} ${order.shippingAddress!.lastName ?? ''}',
                          ),
                          _buildDetailRow('المدينة',
                              order.shippingAddress!.city ?? 'غير متوفر'),
                          _buildDetailRow('الشارع',
                              order.shippingAddress!.street ?? 'غير متوفر'),
                          _buildDetailRow(
                              'الهاتف',
                              order.shippingAddress!.phoneNumber ??
                                  'غير متوفر'),
                        ],
                      ],
                    ),

                    verticalSpace(16),

                    // Payment Info Card
                    _buildDetailSection(
                      title: 'معلومات الدفع',
                      icon: Icons.payment_rounded,
                      children: [
                        _buildDetailRow('المجموع الفرعي',
                            '${order.subTotal?.toStringAsFixed(2) ?? '0.00'} جنيه'),
                        _buildDetailRow('الإجمالي',
                            '${order.total?.toStringAsFixed(2) ?? '0.00'} جنيه'),
                        if (order.deliveryMethodName != null ||
                            order.deliveryMethod != null)
                          _buildDetailRow(
                              'طريقة التوصيل',
                              order.deliveryMethodName ??
                                  order.deliveryMethod?.name ??
                                  'غير متوفر'),
                      ],
                    ),

                    verticalSpace(16),

                    // Order Items
                    _buildDetailSection(
                      title: 'المنتجات (${order.orderItems?.length ?? 0})',
                      icon: Icons.shopping_bag_rounded,
                      children: order.orderItems
                              ?.map((item) => _buildOrderItemRow(item))
                              .toList() ??
                          [],
                    ),
                  ],
                ),
              ),
            ),

            // Action Buttons Section
            _buildOrderActionButtons(context, order),
          ],
        ),
      ),
    );
  }

  /// Build action buttons based on order status
  Widget _buildOrderActionButtons(BuildContext context, OrderModel order) {
    // Get current order status (0=Pending, 1=Accepted, 2=Rejected, 3=Received)
    final int currentStatus = order.status ?? provider.selectedOrderStatus;

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Show different buttons based on current status
            if (currentStatus == 0) ...[
              // Pending - Show Accept and Reject buttons
              Row(
                children: [
                  Expanded(
                    child: _buildOrderActionButton(
                      context: context,
                      label: 'قبول الطلب',
                      icon: Icons.check_circle_outline,
                      color: AppColors.successColor,
                      onPressed: () => _handleOrderAction(
                        context: context,
                        orderId: order.id!,
                        action: 'accept',
                      ),
                    ),
                  ),
                  horizontalSpace(12),
                  Expanded(
                    child: _buildOrderActionButton(
                      context: context,
                      label: 'رفض الطلب',
                      icon: Icons.cancel_outlined,
                      color: AppColors.accentRose,
                      isOutlined: true,
                      onPressed: () => _handleOrderAction(
                        context: context,
                        orderId: order.id!,
                        action: 'reject',
                      ),
                    ),
                  ),
                ],
              ),
            ] else if (currentStatus == 1) ...[
              // Accepted - Show Mark as Received button
              _buildOrderActionButton(
                context: context,
                label: 'تم التسليم',
                icon: Icons.done_all_rounded,
                color: AppColors.accentTeal,
                onPressed: () => _handleOrderAction(
                  context: context,
                  orderId: order.id!,
                  action: 'receive',
                ),
              ),
            ] else if (currentStatus == 2) ...[
              // Rejected - Show option to re-accept
              _buildOrderActionButton(
                context: context,
                label: 'إعادة قبول الطلب',
                icon: Icons.refresh_rounded,
                color: AppColors.successColor,
                onPressed: () => _handleOrderAction(
                  context: context,
                  orderId: order.id!,
                  action: 'accept',
                ),
              ),
            ] else ...[
              // Received - Order completed, show info
              Container(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                decoration: BoxDecoration(
                  color: AppColors.accentTeal.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: AppColors.accentTeal,
                      size: 20.sp,
                    ),
                    horizontalSpace(8),
                    Text(
                      'تم تسليم الطلب بنجاح',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accentTeal,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOrderActionButton({
    required BuildContext context,
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    bool isOutlined = false,
  }) {
    return ElevatedButton(
      onPressed: provider.isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isOutlined ? Colors.white : color,
        foregroundColor: isOutlined ? color : Colors.white,
        padding: EdgeInsets.symmetric(vertical: 14.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
          side: isOutlined
              ? BorderSide(color: color, width: 1.5)
              : BorderSide.none,
        ),
        elevation: isOutlined ? 0 : 2,
      ),
      child: provider.isLoading
          ? SizedBox(
              width: 20.w,
              height: 20.w,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: isOutlined ? color : Colors.white,
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18.sp),
                horizontalSpace(8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _handleOrderAction({
    required BuildContext context,
    required int orderId,
    required String action,
  }) async {
    bool success = false;

    switch (action) {
      case 'accept':
        success = await provider.acceptOrder(orderId);
        break;
      case 'reject':
        success = await provider.rejectOrder(orderId);
        break;
      case 'receive':
        success = await provider.markOrderReceived(orderId);
        break;
    }

    if (success && context.mounted) {
      Navigator.pop(context);
    }
  }

  Widget _buildDetailSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.lightGrey.withOpacity(0.3),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primaryColor, size: 20.sp),
              horizontalSpace(8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkText,
                ),
              ),
            ],
          ),
          verticalSpace(12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              color: AppColors.greyColor,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.darkText,
              ),
              textAlign: TextAlign.left,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItemRow(OrderItems item) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: [
          // Product Image
          Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              color: AppColors.lightGrey,
              borderRadius: BorderRadius.circular(8.r),
              image: item.productImageUrl != null
                  ? DecorationImage(
                      image: NetworkImage(item.productImageUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: item.productImageUrl == null
                ? Icon(
                    Icons.image_outlined,
                    color: AppColors.greyColor,
                    size: 24.sp,
                  )
                : null,
          ),
          horizontalSpace(12),

          // Product Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName ?? 'منتج',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.darkText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                verticalSpace(4),
                Text(
                  '${item.price?.toStringAsFixed(2) ?? '0.00'} جنيه × ${item.quantity ?? 1}',
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: AppColors.greyColor,
                  ),
                ),
              ],
            ),
          ),

          // Total
          Text(
            '${((item.price ?? 0) * (item.quantity ?? 1)).toStringAsFixed(2)} جنيه',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManagementSection(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(20.w),
      child: Column(
        children: [
          // Shops Management - Featured Card
          _buildFeaturedCard(
            title: 'إدارة المحلات',
            subtitle: 'إضافة وتعديل وحذف المحلات التجارية',
            icon: Icons.store_rounded,
            gradient: AppColors.primaryGradient,
            shopsCount: provider.shops.length,
            onTap: () => navigateTo(VendorShopsScreen()),
          ),

          verticalSpace(16),

          // Three cards row
          Row(
            children: [
              // Notifications
              Expanded(
                child: Consumer<NotificationsProvider>(
                  builder: (context, notifProvider, _) {
                    return _buildActionCard(
                      title: 'الإشعارات',
                      icon: IconlyBold.notification,
                      color: AppColors.accentViolet,
                      badge: notifProvider.unreadNotificationsCount,
                      onTap: () => navigateTo(NotificationsScreen()),
                    );
                  },
                ),
              ),
              horizontalSpace(12),

              // Conversations
              Expanded(
                child: _buildActionCard(
                  title: 'المحادثات',
                  icon: Icons.chat_bubble_rounded,
                  color: AppColors.primaryColor,
                  onTap: () => navigateTo(const ConversationsListScreen()),
                ),
              ),
            ],
          ),

          verticalSpace(12),

          // Profile card - full width
          Row(
            children: [
              Expanded(
                child: _buildActionCard(
                  title: 'الملف الشخصي',
                  icon: IconlyBold.profile,
                  color: AppColors.accentTeal,
                  onTap: () => navigateTo(const CustomerEditProfileScreen()),
                ),
              ),
            ],
          ),

          verticalSpace(16),

          // Logout Card
          _buildLogoutCard(context),
        ],
      ),
    );
  }

  Widget _buildFeaturedCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Gradient gradient,
    required int shopsCount,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryColor.withOpacity(0.35),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 60.w,
              height: 60.w,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Icon(icon, color: Colors.white, size: 30.sp),
            ),
            horizontalSpace(16),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  verticalSpace(4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 12.sp,
                    ),
                  ),
                  verticalSpace(8),
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text(
                      '$shopsCount محلات',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Arrow
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.arrow_forward_rounded,
                color: AppColors.primaryColor,
                size: 22.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required String title,
    required IconData icon,
    required Color color,
    int badge = 0,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(18.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 50.w,
                  height: 50.w,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Icon(icon, color: color, size: 26.sp),
                ),
                if (badge > 0)
                  Positioned(
                    top: -6,
                    right: -6,
                    child: Container(
                      padding: EdgeInsets.all(6.w),
                      decoration: BoxDecoration(
                        color: AppColors.accentRose,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Text(
                        badge > 9 ? '9+' : badge.toString(),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            verticalSpace(12),
            Text(
              title,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.darkText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutCard(BuildContext context) {
    return GestureDetector(
      onTap: () => _showLogoutDialog(context),
      child: Container(
        padding: EdgeInsets.all(18.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: AppColors.accentRose.withOpacity(0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: AppColors.accentRose.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Icon(
                IconlyLight.logout,
                color: AppColors.accentRose,
                size: 24.sp,
              ),
            ),
            horizontalSpace(14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'تسجيل الخروج',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accentRose,
                    ),
                  ),
                  verticalSpace(2),
                  Text(
                    'الخروج من حساب التاجر',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.greyColor,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.accentRose,
              size: 18.sp,
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
          ),
          child: Container(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon
                Container(
                  width: 70.w,
                  height: 70.w,
                  decoration: BoxDecoration(
                    color: AppColors.accentRose.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    IconlyLight.logout,
                    color: AppColors.accentRose,
                    size: 32.sp,
                  ),
                ),
                verticalSpace(20),

                // Title
                Text(
                  'تسجيل الخروج',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkText,
                  ),
                ),
                verticalSpace(10),

                // Message
                Text(
                  'هل أنت متأكد من أنك تريد تسجيل الخروج من حسابك؟',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.greyColor,
                    height: 1.5,
                  ),
                ),
                verticalSpace(24),

                // Buttons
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
                          CacheHelper().clearData();
                          navigateAndFinish(LoginScreen());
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
                          'تسجيل الخروج',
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
        );
      },
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'صباح الخير ☀️';
    if (hour < 17) return 'مساء النور 🌤️';
    return 'مساء الخير 🌙';
  }
}
