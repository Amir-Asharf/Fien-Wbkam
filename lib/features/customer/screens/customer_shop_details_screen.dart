import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/core/methods/handle_request_view.dart';
import 'package:shebin_shop/features/customer/providers/customer_shop_provider.dart';
import 'package:shebin_shop/features/customer/widgets/customer_shop_details_body.dart';
import 'package:shebin_shop/features/vendor/models/shop_model.dart';

class CustomerShopDetailsScreen extends StatelessWidget {
  const CustomerShopDetailsScreen({super.key, required this.shopId});
  final int shopId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CustomerShopProvider()..getShopById(shopId: shopId),
      child: Scaffold(
        body: Consumer<CustomerShopProvider>(builder: (context, provider, child) {
          return handleRequestView(
            statusRequest: provider.statusRequest,
            errorMessage: provider.errorMessage ?? 'هناك مشكله ما',
            body: CustomerShopDetailsBody(shop: provider.shopModel ?? ShopModel()),
            refresh: () => provider.getShopById(shopId: shopId),
          );
        }),
      ),
    );
  }
}