// ignore_for_file: deprecated_member_use
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconly/iconly.dart';
import 'package:shebin_shop/constants/show_message.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/methods/send_whatsapp_message.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/core/widgets/main_button.dart';
import 'package:shebin_shop/features/vendor/models/shop_model.dart';
import 'package:shebin_shop/features/vendor/screens/edit_shop_screen.dart';
import 'package:shebin_shop/features/vendor/screens/vendor_shop_details_screen.dart';
import 'package:shebin_shop/features/vendor/widgets/shop_status.dart';
import 'package:url_launcher/url_launcher.dart';

class VendorShopWidget extends StatelessWidget {
  const VendorShopWidget({
    super.key,
    required this.shop,
    required this.onDelete,
  });

  final ShopModel shop;
  final Function onDelete;

  @override
  Widget build(BuildContext context) {
    // Check if shop is pending
    bool isPending =
        shop.status?.toLowerCase() == 'pending' || shop.status == 'Rejected';

    return Column(
      children: [
        Stack(
          children: [
            // Main shop card
            GestureDetector(
              onTap: !isPending
                  ? () => navigateTo(VendorShopDetailsScreen(shopId: shop.id!))
                  : null,
              child: Card(
                color: AppColors.whiteColor,
                margin: EdgeInsets.only(bottom: 16),
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: AppColors.greyColor.withAlpha(10),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CachedNetworkImage(
                                imageUrl: shop.logoUrl!,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Center(
                                  child: CircularProgressIndicator(),
                                ),
                                errorWidget: (context, url, error) => Icon(
                                  Icons.store,
                                  size: 30,
                                  color: AppColors.secondryClr,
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
                                  shop.name!,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: isPending
                                        ? Colors.grey[500]
                                        : Colors.grey[800],
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'التاجر: ${shop.ownerName}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isPending
                                        ? Colors.grey[400]
                                        : Colors.grey[600],
                                  ),
                                ),
                                SizedBox(height: 4),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: getStatusColor(shop.status!)
                                        .withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    handleStatusName(shop.status!),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: getStatusColor(shop.status!),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Action buttons - hide when pending
                          if (!isPending)
                            Row(
                              children: [
                                IconButton(
                                  icon:
                                      Icon(Icons.edit, color: Colors.blue[600]),
                                  onPressed: () =>
                                      navigateTo(EditShopScreen(shop: shop)),
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete,
                                      color: Colors.red[600]),
                                  onPressed: () {
                                    onDelete();
                                  },
                                ),
                              ],
                            ),
                        ],
                      ),
                      SizedBox(height: 12),
                      Text(
                        shop.description!,
                        style: TextStyle(
                          fontSize: 14,
                          color:
                              isPending ? Colors.grey[500] : Colors.grey[700],
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: 8),
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: isPending ? Colors.grey[100] : Colors.blue[50],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          shop.mainCategoryName!,
                          style: TextStyle(
                            fontSize: 12,
                            color: isPending
                                ? Colors.grey[500]
                                : AppColors.primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Pending overlay
            if (isPending)
              Positioned.fill(
                child: Container(
                  margin: EdgeInsets.only(bottom: 16.h),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.65),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Icon(
                            IconlyBold.lock,
                            size: 36,
                            color: Colors.orange[600],
                          ),
                        ),
                        SizedBox(height: 16),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Text(
                            shop.status == "Rejected"
                                ? "تم رفض المتجر"
                                : 'في انتظار الموافقة',
                            style: TextStyle(
                              color: Colors.orange[700],
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        verticalSpace(10),
        Visibility(
          visible: shop.status == "Rejected",
          child: MainButton(
            title: "تواصل مع المسؤل",
            onPressed: () async {
              sendWhatsappMessage();
              // final url = 'https://wa.me/+201067210792';
              // if (await canLaunch(url)) {
              //   await launch(url);
              // } else {
              //   showErrorToast("لا يمكنك التواصل حاليا");
              // }
            },
          ),
        )
      ],
    );
  }
}
