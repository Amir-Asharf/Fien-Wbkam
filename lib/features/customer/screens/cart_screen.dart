// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/core/methods/check_if_is_login.dart';
import 'package:shebin_shop/core/methods/handle_request_view.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/core/widgets/not_login_widget.dart';
import 'package:shebin_shop/features/customer/models/cart_model.dart';
import 'package:shebin_shop/features/customer/providers/cart_provider.dart';
import 'package:shebin_shop/features/customer/widgets/cart_screen_body.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CartProvider()..getCartData(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'سلة التسوق',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
          
        ),
        body:checkIsLogin() == true ? Consumer<CartProvider>(
          builder: (context, provider, child) {
            return handleRequestView(
              statusRequest: provider.statusRequest,
              errorMessage: provider.errorMessage ?? "هناك مشكله",
              refresh: () => provider.getCartData(),
              body: CartScreenBody(
                cartModel: provider.cartModel ?? CartModel(),
              ),
            );
          },
        ) : NotLoginWidget(),
      ),
    );
  }
}


