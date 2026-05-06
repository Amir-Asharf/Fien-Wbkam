import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/core/methods/handle_request_view.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/features/customer/providers/customer_shop_provider.dart';
import 'package:shebin_shop/features/customer/widgets/store_card_widget.dart';

class CustomerStoresPage extends StatefulWidget {
  const CustomerStoresPage({super.key});

  @override
  State<CustomerStoresPage> createState() => _CustomerStoresPageState();
}

class _CustomerStoresPageState extends State<CustomerStoresPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _isSearchFocused = false;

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

    _searchFocusNode.addListener(() {
      setState(() => _isSearchFocused = _searchFocusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CustomerShopProvider()..getAllShops(),
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Consumer<CustomerShopProvider>(
          builder: (context, provider, child) {
            return handleRequestView(
              statusRequest: provider.statusRequest,
              errorMessage: provider.errorMessage ?? 'هناك مشكله ما',
              refresh: () => provider.getAllShops(),
              body: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  // Modern App Bar
                  _buildSliverAppBar(provider),

                  // Search Bar
                  SliverToBoxAdapter(
                    child: _buildSearchSection(provider),
                  ),

                  // Store Count & Filter
                  if (provider.shops.isNotEmpty)
                    SliverToBoxAdapter(
                      child: _buildStoreCountSection(provider),
                    ),

                  // Content
                  _buildContent(provider),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSliverAppBar(CustomerShopProvider provider) {
    return SliverAppBar(
      expandedHeight: 130.h,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: AppColors.primaryColor,
      surfaceTintColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
          ),
          child: Stack(
            children: [
              // Decorative circles
              Positioned(
                top: -40.h,
                right: -20.w,
                child: Container(
                  width: 150.w,
                  height: 150.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.12),
                  ),
                ),
              ),
              Positioned(
                bottom: -30.h,
                left: -30.w,
                child: Container(
                  width: 100.w,
                  height: 100.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.08),
                  ),
                ),
              ),
              Positioned(
                top: 20.h,
                left: 40.w,
                child: Container(
                  width: 60.w,
                  height: 60.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.06),
                  ),
                ),
              ),

              // Content
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      verticalSpace(10),
                      Row(
                        children: [
                          Container(
                            width: 52.w,
                            height: 52.w,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withOpacity(0.25),
                                  Colors.white.withOpacity(0.15),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.4),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.storefront_rounded,
                              color: Colors.white,
                              size: 28.sp,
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
                                    fontSize: 24.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                verticalSpace(2),
                                Text(
                                  'اكتشف أفضل المتاجر',
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    color: Colors.white.withOpacity(0.85),
                                  ),
                                ),
                              ],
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
      ),
    );
  }

  Widget _buildSearchSection(CustomerShopProvider provider) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        margin: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: _isSearchFocused
                  ? AppColors.primaryColor
                  : Colors.transparent,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: _isSearchFocused
                    ? AppColors.primaryColor.withOpacity(0.15)
                    : AppColors.cardShadow,
                blurRadius: _isSearchFocused ? 20 : 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            style: TextStyle(
              fontSize: 15.sp,
              color: AppColors.darkText,
            ),
            decoration: InputDecoration(
              hintText: 'ابحث عن متجر...',
              hintStyle: TextStyle(
                fontSize: 15.sp,
                color: AppColors.greyMedium,
              ),
              prefixIcon: Container(
                margin: EdgeInsets.all(12.w),
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  gradient: _isSearchFocused
                      ? AppColors.primaryGradient
                      : LinearGradient(
                          colors: [
                            AppColors.greyMedium.withOpacity(0.2),
                            AppColors.greyMedium.withOpacity(0.1),
                          ],
                        ),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  Icons.search_rounded,
                  color: _isSearchFocused ? Colors.white : AppColors.greyMedium,
                  size: 20.sp,
                ),
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? GestureDetector(
                      onTap: () {
                        _searchController.clear();
                        provider.clearSearch();
                        setState(() {});
                      },
                      child: Container(
                        margin: EdgeInsets.all(12.w),
                        padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: AppColors.greyMedium.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          color: AppColors.greyMedium,
                          size: 18.sp,
                        ),
                      ),
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 16.h,
              ),
            ),
            onChanged: (value) {
              provider.searchShops(value);
              setState(() {});
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStoreCountSection(CustomerShopProvider provider) {
    return Container(
      margin: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(20.r),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryColor.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.store_rounded,
                  color: Colors.white,
                  size: 16.sp,
                ),
                horizontalSpace(6),
                Text(
                  '${provider.shops.length} متجر',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          if (_searchController.text.isNotEmpty)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.filter_list_rounded,
                    color: AppColors.primaryColor,
                    size: 16.sp,
                  ),
                  horizontalSpace(4),
                  Text(
                    'نتائج البحث',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContent(CustomerShopProvider provider) {
    // Case 1: No shops at all
    if (provider.shops.isEmpty && _searchController.text.isEmpty) {
      return SliverFillRemaining(
        child: _buildNoShopsAvailable(provider),
      );
    }

    // Case 2: Search returned no results
    if (provider.shops.isEmpty && _searchController.text.isNotEmpty) {
      return SliverFillRemaining(
        child: _buildEmptySearchResults(provider),
      );
    }

    // Shops list
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 100.h),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: Duration(milliseconds: 400 + (index * 100)),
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
              child: Padding(
                padding: EdgeInsets.only(bottom: 16.h),
                child: StoreCard(store: provider.shops[index]),
              ),
            );
          },
          childCount: provider.shops.length,
        ),
      ),
    );
  }

  Widget _buildNoShopsAvailable(CustomerShopProvider provider) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120.w,
              height: 120.w,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryColor.withOpacity(0.15),
                    AppColors.primaryColor.withOpacity(0.05),
                  ],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryColor.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(
                Icons.storefront_rounded,
                size: 60.sp,
                color: AppColors.primaryColor.withOpacity(0.6),
              ),
            ),
            verticalSpace(24),
            Text(
              'لا توجد متاجر',
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.darkText,
              ),
            ),
            verticalSpace(10),
            Text(
              'لم يتم العثور على أي متاجر في الوقت الحالي\nيرجى المحاولة لاحقاً',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.greyColor,
                height: 1.5,
              ),
            ),
            verticalSpace(28),
            GestureDetector(
              onTap: () => provider.getAllShops(),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 14.h),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(14.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.refresh_rounded,
                      color: Colors.white,
                      size: 20.sp,
                    ),
                    horizontalSpace(8),
                    Text(
                      'تحديث',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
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

  Widget _buildEmptySearchResults(CustomerShopProvider provider) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100.w,
              height: 100.w,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.greyMedium.withOpacity(0.15),
                    AppColors.greyMedium.withOpacity(0.05),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.search_off_rounded,
                size: 50.sp,
                color: AppColors.greyMedium,
              ),
            ),
            verticalSpace(20),
            Text(
              'لا توجد نتائج',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.darkText,
              ),
            ),
            verticalSpace(8),
            Text(
              'لا توجد متاجر تطابق بحثك\nجرب البحث بكلمات مختلفة',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.greyColor,
                height: 1.5,
              ),
            ),
            verticalSpace(24),
            GestureDetector(
              onTap: () {
                _searchController.clear();
                provider.clearSearch();
                setState(() {});
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: AppColors.primaryColor,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.cardShadow,
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.clear_rounded,
                      color: AppColors.primaryColor,
                      size: 18.sp,
                    ),
                    horizontalSpace(6),
                    Text(
                      'مسح البحث',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryColor,
                      ),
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
}
