// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconly/iconly.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/constants/cache_helper.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/features/auth/screens/login_screen.dart';
import 'package:shebin_shop/features/customer/screens/customer_edit_profile_screen.dart';
import 'package:shebin_shop/features/notifications/notifications_provider.dart';
import 'package:shebin_shop/features/notifications/notifications_screen.dart';
import 'package:shebin_shop/features/super_admin/screens/admin_orders_screen.dart';
import 'package:shebin_shop/features/super_admin/screens/admin_shops_screen.dart';
import 'package:shebin_shop/features/super_admin/screens/admin_offers_screen.dart';
import 'package:shebin_shop/features/chat/conversations_list_screen.dart';
import 'package:shebin_shop/core/widgets/theme_toggle_button.dart';

/// ═══════════════════════════════════════════════════════════════
/// SUPER ADMIN DASHBOARD - Dark Glassmorphism Premium
/// ═══════════════════════════════════════════════════════════════

class SuperAdminDashboard extends StatefulWidget {
  const SuperAdminDashboard({super.key});

  @override
  State<SuperAdminDashboard> createState() => _SuperAdminDashboardState();
}

class _SuperAdminDashboardState extends State<SuperAdminDashboard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  String _currentTime = '';
  String _currentDate = '';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _updateDateTime();
    _timer =
        Timer.periodic(const Duration(seconds: 1), (_) => _updateDateTime());
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _animationController, curve: Curves.easeOut));

    _animationController.forward();
  }

  void _updateDateTime() {
    final now = DateTime.now();
    setState(() {
      _currentTime = _formatTime(now);
      _currentDate = _formatDate(now);
    });
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final period = dt.hour >= 12 ? 'م' : 'ص';
    return '${hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} $period';
  }

  String _formatDate(DateTime dt) {
    const arabicDays = [
      'الأحد',
      'الإثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت'
    ];
    const arabicMonths = [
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
    return '${arabicDays[dt.weekday % 7]}، ${dt.day} ${arabicMonths[dt.month - 1]} ${dt.year}';
  }

  @override
  void dispose() {
    _animationController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'صباح الخير';
    if (hour < 17) return 'مساء الخير';
    return 'مساء الخير';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Theme.of(context).scaffoldBackgroundColor, // Dynamic Background
      body: Stack(
        children: [
          // Background Gradient Orbs
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryColor.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            left: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accentTeal.withValues(alpha: 0.05),
              ),
            ),
          ),

          // Content
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    // Header
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 10.h),
                      sliver: SliverToBoxAdapter(child: _buildGlassHeader()),
                    ),

                    // Quick Stats
                    SliverPadding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 20.w, vertical: 10.h),
                      sliver: SliverToBoxAdapter(child: _buildStatsRow()),
                    ),

                    // Section Title
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(24.w, 20.h, 24.w, 16.h),
                      sliver: SliverToBoxAdapter(
                        child: Text(
                          'الإجراءات السريعة',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color:
                                Theme.of(context).textTheme.titleLarge?.color,
                          ),
                        ),
                      ),
                    ),

                    // Actions Grid
                    SliverPadding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      sliver: SliverToBoxAdapter(child: _buildActionsGrid()),
                    ),

                    // Logout
                    SliverPadding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 20.w, vertical: 30.h),
                      sliver: SliverToBoxAdapter(child: _buildLogoutButton()),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassHeader() {
    final userName =
        CacheHelper().getDataString(key: "displayName") ?? 'المشرف';

    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color?.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(30.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Greeting Column
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getGreeting(),
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.color
                          ?.withValues(alpha: 0.6),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    userName,
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.titleLarge?.color,
                    ),
                  ),
                ],
              ),

              // Clock Capsule
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(50.r),
                  border: Border.all(
                    color: AppColors.primaryColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.access_time_filled_rounded,
                      color: AppColors.primaryColor,
                      size: 16.sp,
                    ),
                    horizontalSpace(8),
                    Text(
                      _currentTime,
                      style: TextStyle(
                        fontFamily: "Cairo",
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              horizontalSpace(8),
              const ThemeToggleButton(),
            ],
          ),
          verticalSpace(20),
          Divider(color: Theme.of(context).dividerColor, height: 1),
          verticalSpace(16),
          Row(
            children: [
              Icon(
                Icons.calendar_month_rounded,
                color: Colors.grey[400],
                size: 16.sp,
              ),
              horizontalSpace(8),
              Text(
                _currentDate,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: Colors.grey[400],
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  'المشرف العام',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildStatGlassCard(
            title: 'المحلات',
            value: '-', // Needs API integration
            icon: Icons.storefront_rounded,
            color: const Color(0xFF00E5FF), // Cyan Accent
          ),
        ),
        horizontalSpace(12),
        Expanded(
          child: _buildStatGlassCard(
            title: 'الطلبات',
            value: '-', // Needs API integration
            icon: Icons.shopping_bag_rounded,
            color: const Color(0xFF00FF94), // Green Accent
          ),
        ),
        horizontalSpace(12),
        Expanded(
          child: Consumer<NotificationsProvider>(
            builder: (context, provider, _) {
              return _buildStatGlassCard(
                title: 'الإشعارات',
                value: provider.unreadNotificationsCount.toString(),
                icon: Icons.notifications_rounded,
                color: const Color(0xFFFF4081), // Pink Accent
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatGlassCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color?.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20.sp),
          ),
          verticalSpace(12),
          Text(
            value,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12.sp,
              color: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.color
                  ?.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionsGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildActionTile(
                title: 'إدارة المحلات',
                subtitle: 'إضافة وتعديل المحلات',
                icon: IconlyBold.category,
                color: const Color(0xFF2979FF), // Blue
                onTap: () => navigateTo(AdminShopsScreen()),
              ),
            ),
            horizontalSpace(12),
            Expanded(
              child: _buildActionTile(
                title: 'إدارة الطلبات',
                subtitle: 'متابعة الطلبات الحالية',
                icon: IconlyBold.bag,
                color: const Color(0xFF00C853), // Green
                onTap: () => navigateTo(AdminOrdersScreen()),
              ),
            ),
          ],
        ),
        verticalSpace(12),
        Row(
          children: [
            Expanded(
              child: _buildActionTile(
                title: 'إدارة العروض',
                subtitle: 'العروض الترويجية',
                icon: IconlyBold.discount,
                color: const Color(0xFFFFAB00), // Amber
                onTap: () => navigateTo(AdminOffersScreen()),
              ),
            ),
            horizontalSpace(12),
            Expanded(
              child: _buildActionTile(
                title: 'المحادثات',
                subtitle: 'رسائل المشرفين',
                icon: IconlyBold.chat,
                color: const Color(0xFFEA80FC), // Purple
                onTap: () => navigateTo(const ConversationsListScreen()),
              ),
            ),
          ],
        ),
        verticalSpace(12),
        Row(
          children: [
            Expanded(
              child: _buildActionTile(
                title: 'الملف الشخصي',
                subtitle: 'تعديل البيانات والصورة',
                icon: IconlyBold.profile,
                color: const Color(0xFF00BCD4), // Teal
                onTap: () => navigateTo(const CustomerEditProfileScreen()),
              ),
            ),
            horizontalSpace(12),
            Expanded(
              child: _buildActionTile(
                title: 'الإشعارات',
                subtitle: 'عرض التنبيهات',
                icon: IconlyBold.notification,
                color: const Color(0xFFFF5252), // Red
                onTap: () => navigateTo(NotificationsScreen()),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color?.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.05),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Icon(icon, color: color, size: 28.sp),
            ),
            verticalSpace(16),
            Text(
              title,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            verticalSpace(4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12.sp,
                color: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.color
                    ?.withValues(alpha: 0.6),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFullWidthAction({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color?.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.05),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Icon(icon, color: color, size: 28.sp),
            ),
            horizontalSpace(16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.color
                          ?.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              IconlyLight.arrow_left_2,
              color: Theme.of(context).iconTheme.color?.withValues(alpha: 0.3),
              size: 20.sp,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return GestureDetector(
      onTap: _showLogoutDialog,
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: const Color(0xFFFF5252).withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: const Color(0xFFFF5252).withValues(alpha: 0.1),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: const Color(0xFFFF5252).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                IconlyBold.logout,
                color: const Color(0xFFFF5252),
                size: 20.sp,
              ),
            ),
            horizontalSpace(12),
            Text(
              'تسجيل الخروج',
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFFF5252),
              ),
            ),
            const Spacer(),
            Icon(
              IconlyLight.arrow_left_2,
              color: const Color(0xFFFF5252).withValues(alpha: 0.5),
              size: 18.sp,
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).dialogBackgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
          side: BorderSide(color: Theme.of(context).dividerColor),
        ),
        title: Row(
          children: [
            Icon(IconlyBold.logout,
                color: const Color(0xFFFF5252), size: 24.sp),
            horizontalSpace(12),
            Text(
              'تسجيل الخروج',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.titleLarge?.color,
              ),
            ),
          ],
        ),
        content: Text(
          'هل أنت متأكد من أنك تريد تسجيل الخروج؟',
          style: TextStyle(
            fontSize: 14.sp,
            color: Colors.grey[400],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'إلغاء',
              style: TextStyle(
                color: Colors.grey[500],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              CacheHelper().clearData();
              navigateAndFinish(const LoginScreen());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF5252),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              elevation: 0,
            ),
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
  }
}
