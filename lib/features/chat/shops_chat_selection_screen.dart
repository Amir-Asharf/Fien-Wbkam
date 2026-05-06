// ignore_for_file: deprecated_member_use

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/app_constants.dart';
import '../../constants/cache_helper.dart';
import '../../constants/show_message.dart';
import '../../core/methods/handle_request_view.dart';
import '../../core/methods/navigaton.dart';
import '../../core/methods/spaces.dart';
import '../../core/methods/status_request.dart';
import '../../core/styles/app_colors.dart';
import '../../data/repository_model.dart';
import '../super_admin/repository/admin_shops_repo.dart';
import '../vendor/models/shop_model.dart';
import 'chat_screen.dart';

/// Screen for SuperAdmin to select a shop and start a conversation
class ShopsChatSelectionScreen extends StatefulWidget {
  const ShopsChatSelectionScreen({super.key});

  @override
  State<ShopsChatSelectionScreen> createState() =>
      _ShopsChatSelectionScreenState();
}

class _ShopsChatSelectionScreenState extends State<ShopsChatSelectionScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  final TextEditingController _searchController = TextEditingController();

  // State
  List<ShopModel> allShops = [];
  List<ShopModel> filteredShops = [];
  StatusRequest statusRequest = StatusRequest.initial;
  String? errorMessage;
  bool isCreatingConversation = false;
  String? selectedShopOwnerId;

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
    _animationController.forward();
    _loadShops();
  }

  Future<void> _loadShops() async {
    setState(() {
      statusRequest = StatusRequest.loading;
      allShops = [];
      filteredShops = [];
    });

    try {
      RepositoryModel result = await AdminShopsRepo().getAllShops();

      if (result.success && result.data != null) {
        String? currentUserId = CacheHelper().getData(key: "userId");

        // Load ALL shops from all categories
        // Accepted shops
        if (result.data['accepted'] != null) {
          for (var element in result.data['accepted']) {
            final shop = ShopModel.fromJson(element);
            shop.status = 'accepted';
            if (shop.ownerId != currentUserId) {
              allShops.add(shop);
            }
          }
        }
        // Pending shops
        if (result.data['pending'] != null) {
          for (var element in result.data['pending']) {
            final shop = ShopModel.fromJson(element);
            shop.status = 'pending';
            if (shop.ownerId != currentUserId) {
              allShops.add(shop);
            }
          }
        }
        // Rejected shops
        if (result.data['rejected'] != null) {
          for (var element in result.data['rejected']) {
            final shop = ShopModel.fromJson(element);
            shop.status = 'rejected';
            if (shop.ownerId != currentUserId) {
              allShops.add(shop);
            }
          }
        }

        filteredShops = List.from(allShops);
        statusRequest = StatusRequest.success;
      } else {
        if (result.statusCode == INTERNET_ERROR_CODE) {
          statusRequest = StatusRequest.offlineFailure;
          errorMessage = "تحقق من اتصالك بالإنترنت";
        } else {
          statusRequest = StatusRequest.failure;
          errorMessage = result.message ?? "حدث خطأ أثناء تحميل المحلات";
        }
      }
    } catch (e) {
      log("Error loading shops: $e");
      statusRequest = StatusRequest.failure;
      errorMessage = "حدث خطأ غير متوقع";
    }

    setState(() {});
  }

  void _filterShops(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredShops = List.from(allShops);
      } else {
        filteredShops = allShops.where((shop) {
          final name = shop.name?.toLowerCase() ?? '';
          final ownerName = shop.ownerName?.toLowerCase() ?? '';
          final category = shop.mainCategoryName?.toLowerCase() ?? '';
          final searchLower = query.toLowerCase();
          return name.contains(searchLower) ||
              ownerName.contains(searchLower) ||
              category.contains(searchLower);
        }).toList();
      }
    });
  }

  Future<void> _startConversation(ShopModel shop) async {
    if (shop.ownerId == null) {
      showErrorToast("لا يمكن بدء محادثة مع هذا المحل");
      return;
    }

    // Check if trying to chat with self
    final currentUserId = CacheHelper().getData(key: "userId");
    if (shop.ownerId == currentUserId) {
      showErrorToast("لا يمكنك بدء محادثة مع نفسك");
      return;
    }

    setState(() {
      isCreatingConversation = true;
      selectedShopOwnerId = shop.ownerId;
    });

    // Navigate to chat screen directly
    // Conversation will be created automatically when first message is sent
    log("Starting chat with shop owner: ${shop.ownerId}");

    navigateTo(ChatScreen(
      adminId: shop.ownerId,
      adminName: shop.ownerName ?? shop.name ?? "صاحب المحل",
      adminImage: shop.logoUrl,
    ));

    setState(() {
      isCreatingConversation = false;
      selectedShopOwnerId = null;
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: _buildAppBar(),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: handleRequestView(
          statusRequest: statusRequest,
          errorMessage: errorMessage ?? "حدث خطأ ما",
          refresh: () => _loadShops(),
          body: Column(
            children: [
              // Search bar
              _buildSearchBar(),

              // Shops count
              _buildShopsCount(),

              // Shops list
              Expanded(
                child: _buildShopsList(),
              ),
            ],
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
      centerTitle: true,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.storefront_rounded,
              color: Colors.white,
              size: 20.sp,
            ),
          ),
          horizontalSpace(12),
          Text(
            "اختر محل للمحادثة",
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        textDirection: TextDirection.rtl,
        decoration: InputDecoration(
          hintText: "ابحث عن محل...",
          hintStyle: TextStyle(
            color: AppColors.greyText,
            fontSize: 14.sp,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: AppColors.greyColor,
            size: 22.sp,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    color: AppColors.greyColor,
                    size: 20.sp,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    _filterShops('');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 20.w,
            vertical: 16.h,
          ),
        ),
        style: TextStyle(
          fontSize: 14.sp,
          color: AppColors.darkText,
        ),
        onChanged: _filterShops,
      ),
    );
  }

  Widget _buildShopsCount() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.1),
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
                  "${filteredShops.length} محل",
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Text(
            "اضغط على المحل لبدء المحادثة",
            style: TextStyle(
              fontSize: 12.sp,
              color: AppColors.greyText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShopsList() {
    if (filteredShops.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () => _loadShops(),
      color: AppColors.primaryColor,
      child: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        itemCount: filteredShops.length,
        itemBuilder: (context, index) {
          return _buildShopCard(filteredShops[index], index);
        },
      ),
    );
  }

  Widget _buildShopCard(ShopModel shop, int index) {
    final isLoading =
        isCreatingConversation && selectedShopOwnerId == shop.ownerId;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + (index * 80)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16.r),
            onTap:
                isCreatingConversation ? null : () => _startConversation(shop),
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Row(
                children: [
                  // Shop Logo
                  _buildShopAvatar(shop),
                  horizontalSpace(14),

                  // Shop Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Shop name
                        Text(
                          shop.name ?? "محل بدون اسم",
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkText,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        verticalSpace(4),

                        // Owner name
                        Row(
                          children: [
                            Icon(
                              Icons.person_outline_rounded,
                              size: 14.sp,
                              color: AppColors.greyColor,
                            ),
                            horizontalSpace(4),
                            Expanded(
                              child: Text(
                                shop.ownerName ?? "صاحب المحل",
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: AppColors.greyColor,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        verticalSpace(4),

                        // Category and Status badges row
                        Row(
                          children: [
                            // Category badge
                            if (shop.mainCategoryName != null)
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.w,
                                  vertical: 2.h,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Text(
                                  shop.mainCategoryName!,
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    color: AppColors.primaryColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            if (shop.mainCategoryName != null)
                              horizontalSpace(6),
                            // Status badge
                            _buildStatusBadge(shop.status),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Chat button
                  horizontalSpace(8),
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(12.r),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryColor.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: isLoading
                        ? SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Icon(
                            Icons.chat_bubble_rounded,
                            color: Colors.white,
                            size: 20.sp,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShopAvatar(ShopModel shop) {
    return Container(
      width: 60.w,
      height: 60.w,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: shop.logoUrl != null && shop.logoUrl!.isNotEmpty
          ? ClipRRect(
              borderRadius: BorderRadius.circular(14.r),
              child: Image.network(
                shop.logoUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.store_rounded,
                  color: Colors.white,
                  size: 28.sp,
                ),
              ),
            )
          : Icon(
              Icons.store_rounded,
              color: Colors.white,
              size: 28.sp,
            ),
    );
  }

  Widget _buildStatusBadge(String? status) {
    Color badgeColor;
    String statusText;
    IconData statusIcon;

    switch (status) {
      case 'accepted':
        badgeColor = AppColors.successColor;
        statusText = 'مفعّل';
        statusIcon = Icons.check_circle_rounded;
        break;
      case 'pending':
        badgeColor = AppColors.warningColor;
        statusText = 'قيد المراجعة';
        statusIcon = Icons.access_time_rounded;
        break;
      case 'rejected':
        badgeColor = AppColors.redColor;
        statusText = 'مرفوض';
        statusIcon = Icons.cancel_rounded;
        break;
      default:
        badgeColor = AppColors.greyColor;
        statusText = 'غير معروف';
        statusIcon = Icons.help_outline_rounded;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: badgeColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            statusIcon,
            size: 10.sp,
            color: badgeColor,
          ),
          horizontalSpace(3),
          Text(
            statusText,
            style: TextStyle(
              fontSize: 9.sp,
              color: badgeColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.5,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(40.w),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.store_mall_directory_rounded,
                  size: 72.sp,
                  color: AppColors.primaryColor,
                ),
              ),
              verticalSpace(32),
              Text(
                _searchController.text.isNotEmpty
                    ? "لا توجد نتائج"
                    : "لا توجد محلات",
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkText,
                ),
              ),
              verticalSpace(12),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 40.w),
                child: Text(
                  _searchController.text.isNotEmpty
                      ? "جرب البحث بكلمات أخرى"
                      : "لا توجد محلات متاحة للمحادثة حالياً",
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.greyColor,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
