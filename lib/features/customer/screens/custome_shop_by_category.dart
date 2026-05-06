import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/core/methods/handle_request_view.dart';
import 'package:shebin_shop/core/methods/navigaton.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/features/customer/providers/customer_shop_provider.dart';
import 'package:shebin_shop/features/customer/screens/customer_offer_screen.dart';
import 'package:shebin_shop/features/customer/widgets/store_card_widget.dart';

class CustomeShopByCategory extends StatelessWidget {
  const CustomeShopByCategory({super.key, required this.catdId, required this.catdName});
  final int catdId;
  final String catdName;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CustomerShopProvider()..getAlShopsByCatID(catdId),
      child: Scaffold(
        appBar: AppBar(
          title: Text(catdName),
          foregroundColor: AppColors.whiteColor,
          backgroundColor: AppColors.primaryColor,
          elevation: 0,
          surfaceTintColor: AppColors.primaryColor,
        ),
        body:Consumer<CustomerShopProvider>(
          builder: (context , provider , child) {
            return handleRequestView(
              statusRequest: provider.statusRequest,
              errorMessage: provider.errorMessage ?? "هناك  خطأ ما",
              refresh: () => provider.getAlShopsByCatID(catdId),
              body: RefreshIndicator(
                onRefresh: () async {
                  await provider.getAlShopsByCatID(catdId);
                },
                child: Column(
                  children: [
                     Visibility(
                        visible: provider.offers.isNotEmpty,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'العروض',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              verticalSpace(16),
                              SizedBox(
                                height: 160.h,
                                child: Swiper(
                                  onTap: (index) {
                                    navigateTo(CustomerOfferScreen(
                                        offerModel: provider.offers[index]));
                                  },
                                  itemBuilder: (BuildContext context, int index) {
                                    var offer = provider.offers[index];
                                    return CachedNetworkImage(
                                      imageUrl: offer.imageUrl ?? "",
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => Center(
                                          child: CircularProgressIndicator()),
                                      errorWidget: (context, url, error) =>
                                          Center(child: Icon(Icons.error)),
                                    );
                                  },
                                  itemCount: provider.offers.length,
                                  pagination: SwiperPagination(
                                      builder: DotSwiperPaginationBuilder(
                                    activeColor: AppColors.primaryColor,
                                    color: AppColors.lightGrey,
                                  )),
                                  autoplay: true,
                                ),
                              ),
                              verticalSpace(16),
                            ],
                          ),
                        ),
                      ),
                    Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.symmetric(horizontal: 20 , vertical: 14),
                        itemCount: provider.categoryShops.length,
                        itemBuilder: (context, index) {
                          var store = provider.categoryShops[index];
                          return StoreCard(store: store);
                        },),
                    ),
                  ],
                ),
              ),
            );
          }
        ),
      ),
    );
  }
}