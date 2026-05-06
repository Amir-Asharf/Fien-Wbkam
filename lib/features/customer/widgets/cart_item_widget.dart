// ignore_for_file: deprecated_member_use

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/features/customer/models/cart_model.dart';
import 'package:shebin_shop/features/customer/providers/cart_provider.dart';

class CartItemWidget extends StatelessWidget {
  final Items item;

  const CartItemWidget({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, provider, child) {
        return Container(
          margin: EdgeInsets.only(bottom: 12),
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 5,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey[100],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: item.imageUrl!,
                    fit: BoxFit.cover,
                    placeholder: (context, url) =>
                        Center(child: CircularProgressIndicator()),
                    errorWidget: (context, error, stackTrace) {
                      return Container(
                        color: AppColors.primaryColor.withOpacity(0.1),
                        child: Icon(
                          Icons.image,
                          color: AppColors.primaryColor,
                          size: 30,
                        ),
                      );
                    },
                  ),
                ),
              ),
              horizontalSpace(14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name!,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '${item.price} جنية',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryColor,
                      ),
                    ),
                    SizedBox(height: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey[300]!),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  InkWell(
                                    onTap: () {
                                      if (item.quantity! > 1) {
                                        provider.updateCartItem(
                                          basketId:
                                              provider.cartModel?.id ?? '',
                                          itemId: item.id!,
                                          newQuantity: item.quantity! - 1,
                                        );
                                      } else if (item.quantity! == 1) {
                                        // Show confirmation when trying to remove last item
                                        _showRemoveConfirmation(
                                            context, provider);
                                      }
                                    },
                                    child: Container(
                                      padding: EdgeInsets.all(8),
                                      child: Icon(
                                        Icons.remove,
                                        size: 18,
                                        color: AppColors.primaryColor,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 8),
                                    child: Text(
                                      '${item.quantity}',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[800],
                                      ),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () {
                                      provider.updateCartItem(
                                        basketId: provider.cartModel?.id ?? '',
                                        itemId: item.id!,
                                        newQuantity: item.quantity! + 1,
                                      );
                                    },
                                    child: Container(
                                      padding: EdgeInsets.all(8),
                                      child: Icon(
                                        Icons.add,
                                        size: 18,
                                        color: AppColors.primaryColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Spacer(),
                            // Add delete button
                            InkWell(
                              onTap: () {
                                _showDeleteConfirmation(context, provider);
                              },
                              child: Container(
                                padding: EdgeInsets.all(8),
                                child: Icon(
                                  Icons.delete_outline,
                                  size: 20,
                                  color: Colors.red[400],
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Text(
                          'المجموع: ${item.totalPrice} جنيه',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showRemoveConfirmation(BuildContext context, CartProvider provider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('حذف المنتج'),
          content: Text('هل أنت متأكد من حذف هذا المنتج من السلة؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('إلغاء'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                provider.updateCartItem(
                  basketId: provider.cartModel?.id ?? '',
                  itemId: item.id!,
                  newQuantity: 0, // This will trigger removal
                );
              },
              child: Text('حذف', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteConfirmation(BuildContext context, CartProvider provider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('حذف المنتج'),
          content: Text('هل أنت متأكد من حذف هذا المنتج من السلة؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('إلغاء'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                provider.updateCartItem(
                  basketId: provider.cartModel?.id ?? '',
                  itemId: item.id!,
                  newQuantity: 0, // This will trigger removal
                );
              },
              child: Text('حذف', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}
