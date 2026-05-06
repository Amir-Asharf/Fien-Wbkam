import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/core/methods/handle_request_view.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/core/widgets/empty_list.dart';
import 'package:shebin_shop/features/customer/providers/cheout_provider.dart';
import 'package:shebin_shop/features/customer/widgets/checkout_screen_body.dart';
import 'package:shebin_shop/features/vendor/models/product_model.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key, this.productModel});
  final ProductModel? productModel;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ChekoutProvider()..getDeliveryMethods(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الدفع'),
          backgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
        ),
        body: Consumer<ChekoutProvider>(
          builder: (context, provider, child) {
            return handleRequestView(
                statusRequest: provider.statusRequest,
                errorMessage: provider.errorMessage ?? "هناك مشكله",
                refresh: () => provider.getDeliveryMethods(),
                body: provider.deliveryMethodList.isEmpty
                    ? EmptyList(message: "لا يوجد طرق توصيل بعد")
                    : CheckoutScreenBody(
                        deliveryMethods: provider.deliveryMethodList,
                        productModel: productModel,
                      ));
          },
        ),
      ),
    );
  }
}
