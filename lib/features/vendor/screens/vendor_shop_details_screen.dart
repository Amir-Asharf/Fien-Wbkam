// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/core/methods/handle_request_view.dart';
import 'package:shebin_shop/features/vendor/models/shop_model.dart';
import 'package:shebin_shop/features/vendor/provider/shop_provider.dart';
import 'package:shebin_shop/features/vendor/widgets/shop_details_screen_body.dart';

class VendorShopDetailsScreen extends StatelessWidget {
  const VendorShopDetailsScreen({super.key, required this.shopId});
  final int shopId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ShopProvider()..getShopById(shopId),
      child: Scaffold(
        body: Consumer<ShopProvider>(builder: (context, provider, child) {
          return handleRequestView(
            statusRequest: provider.statusRequest,
            errorMessage: provider.errorMessage ?? 'هناك مشكله ما',
            body:
                ShopDetailsScreenBody(shop: provider.shopModel ?? ShopModel()),
            refresh: () => provider.getShopById(shopId),
          );
        }),
      ),
    );
  }
}
