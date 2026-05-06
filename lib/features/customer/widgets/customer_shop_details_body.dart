// ignore_for_file: deprecated_member_use

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shebin_shop/constants/show_message.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/core/styles/app_styles.dart';
import 'package:shebin_shop/features/customer/screens/customer_product_details_screen.dart';
import 'package:shebin_shop/features/chat/chat_screen.dart';
import 'package:shebin_shop/features/vendor/models/shop_model.dart';
import 'package:shebin_shop/features/vendor/widgets/shop_status.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomerShopDetailsBody extends StatefulWidget {
  final ShopModel shop;

  const CustomerShopDetailsBody({super.key, required this.shop});

  @override
  State<CustomerShopDetailsBody> createState() =>
      _CustomerShopDetailsBodyState();
}

class _CustomerShopDetailsBodyState extends State<CustomerShopDetailsBody>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  Widget _buildEmptyState(String category) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          SizedBox(height: 16),
          Text(
            'لا توجد منتجات في فئة',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          Text(
            category,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryColor,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'اضغط على "إضافة منتج" لإضافة منتجات جديدة',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildProductsList(List<Products> products) {
    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: products.length,
      itemBuilder: (context, index) {
        Products product = products[index];
        return GestureDetector(
          onTap: () => navigateTo(CustomerProductDetailsScreen(
            productId: product.id!,
            productName: product.name!,
          )),
          child: Card(
            color: AppColors.whiteColor,
            elevation: 2,
            margin: EdgeInsets.symmetric(vertical: 6, horizontal: 0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Row(
                children: [
                  // Product Image
                  Container(
                    height: 80,
                    width: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.grey[100],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: product.productImages != null &&
                              product.productImages!.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: product.productImages!.first.imageUrl!,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primaryColor,
                                ),
                              ),
                              errorWidget: (context, url, error) => Icon(
                                Icons.image,
                                size: 30,
                                color: Colors.grey[400],
                              ),
                            )
                          : Icon(
                              Icons.image,
                              size: 30,
                              color: Colors.grey[400],
                            ),
                    ),
                  ),

                  SizedBox(width: 12),

                  // Product Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name ?? 'اسم المنتج غير متوفر',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4),
                        Text(
                          product.description ?? 'وصف المنتج غير متوفر',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              '${product.price?.toStringAsFixed(2) ?? '0.00'} ج.م',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<String> get shopCategories {
    return widget.shop.categories!.map((category) => category.name!).toList();
  }

  // Get products for a specific category
  List<Products> getProductsForCategory(String categoryName) {
    final category =
        widget.shop.categories!.firstWhere((cat) => cat.name == categoryName);
    return category.products ?? [];
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: shopCategories.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.shop.name!,
          style: AppStyles.white20W500,
        ),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: AppColors.whiteColor,
      ),
      body: Column(
        children: [
          // Shop Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: AppColors.greyColor.withAlpha(20),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: widget.shop.logoUrl!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => const Center(
                            child: CircularProgressIndicator(),
                          ),
                          errorWidget: (context, url, error) => Icon(
                            Icons.store,
                            size: 40,
                            color: AppColors.primaryColor,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.shop.name!,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800],
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'التاجر: ${widget.shop.ownerName}',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                          SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: getStatusColor(widget.shop.status!)
                                      .withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  "${widget.shop.totalProducts} منتج",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: getStatusColor(widget.shop.status!),
                                  ),
                                ),
                              ),
                              horizontalSpace(4),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: getStatusColor(widget.shop.status!)
                                      .withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  "${widget.shop.visitCount} 👁️",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: getStatusColor(widget.shop.status!),
                                  ),
                                ),
                              ),
                              horizontalSpace(4),
                            ],
                          ),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              if (widget.shop.facebookUrl != null &&
                                  widget.shop.facebookUrl!.isNotEmpty)
                                InkWell(
                                  onTap: () async {
                                    String url = widget.shop.facebookUrl!;
                                    try {
                                      final Uri uri = Uri.parse(url);
                                      if (await canLaunchUrl(uri)) {
                                        await launchUrl(
                                          uri,
                                          mode: LaunchMode.externalApplication,
                                        );
                                      } else {
                                        showErrorToast('لا يمكن فتح الرابط');
                                      }
                                    } catch (e) {
                                      showErrorToast(
                                          'حدث خطأ أثناء فتح الرابط');
                                    }
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(FontAwesomeIcons.facebook,
                                        size: 20, color: Colors.blue),
                                  ),
                                ),
                              if (widget.shop.facebookUrl != null &&
                                  widget.shop.facebookUrl!.isNotEmpty)
                                horizontalSpace(8),

                              // Chat Button
                              InkWell(
                                onTap: () {
                                  if (widget.shop.ownerId == null) {
                                    showErrorToast(
                                        "لا يمكن بدء محادثة مع هذا المتجر");
                                    return;
                                  }
                                  navigateTo(
                                    ChatScreen(
                                      adminId: widget.shop.ownerId,
                                      adminName: widget.shop.name,
                                      adminImage: widget.shop.logoUrl,
                                      isCustomerChat: true,
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color:
                                        AppColors.primaryColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.chat_bubble_outline_rounded,
                                          size: 18,
                                          color: AppColors.primaryColor),
                                      horizontalSpace(4),
                                      Text(
                                        "محادثة",
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.primaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Text(
                            widget.shop.description!,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[700],
                              height: 1.4,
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
          Divider(height: 1),

          // Products by Category with TabBar
          Expanded(
            child: Column(
              children: [
                // Tab Bar
                Container(
                  color: Colors.white,
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    labelColor: AppColors.primaryColor,
                    unselectedLabelColor: Colors.grey[600],
                    indicatorColor: AppColors.primaryColor,
                    indicatorWeight: 3,
                    tabAlignment: TabAlignment.start,
                    labelStyle: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    unselectedLabelStyle: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                    ),
                    tabs: shopCategories.map((category) {
                      int productCount =
                          getProductsForCategory(category).length;
                      return Tab(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(category),
                            SizedBox(width: 8),
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '$productCount',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),

                // Tab Bar View
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: shopCategories.map((category) {
                      List<Products> categoryProducts =
                          getProductsForCategory(category);

                      return SingleChildScrollView(
                        padding: EdgeInsets.all(16),
                        child: categoryProducts.isEmpty
                            ? _buildEmptyState(category)
                            : _buildProductsList(categoryProducts),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
