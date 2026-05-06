import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/methods/status_request.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/core/styles/app_styles.dart';
import 'package:shebin_shop/core/widgets/auth_form_field.dart';
import 'package:shebin_shop/core/widgets/main_button.dart';
import 'package:shebin_shop/features/vendor/models/product_model.dart';
import 'package:shebin_shop/features/vendor/provider/product_provider.dart';

class EditProductScreen extends StatefulWidget {
  final ProductModel product;

  const EditProductScreen({
    super.key,
    required this.product,
  });

  @override
  State<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Initialize controllers with existing product data
    _nameController.text = widget.product.name ?? '';
    _descriptionController.text = widget.product.description ?? '';
    _priceController.text = widget.product.price?.toString() ?? '';
  }



  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _updateProduct(ProductProvider provider) {
    if (_formKey.currentState!.validate()) {
      provider.editProduct(
          productName: _nameController.text,
          productDetails: _descriptionController.text,
          productPrice: _priceController.text,
          shopId: widget.product.shopId!,
          productId: widget.product.id!);
    }
  }
  Widget _buildCategorySection() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey[50],
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          Icon(
            Icons.category,
            color: Colors.grey[600],
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'فئة المنتج',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  widget.product.categoryName ?? 'غير محدد',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.orange[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'غير قابل للتعديل',
              style: TextStyle(
                fontSize: 12,
                color: Colors.orange[800],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ProductProvider(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'تعديل المنتج',
            style: AppStyles.white20W500,
          ),
          backgroundColor: AppColors.primaryColor,
          foregroundColor: AppColors.whiteColor,
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                verticalSpace(24),
                AuthFormField(
                  controller: _nameController,
                  hintText: 'أدخل اسم المنتج',
                  labelText: 'اسم المنتج',
                  prefixIcon: Icon(Icons.shopping_bag),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'يرجى إدخال اسم المنتج';
                    }
                    return null;
                  },
                ),

                verticalSpace(16),
                AuthFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  hintText: 'أدخل وصف تفصيلي للمنتج',
                  labelText: 'وصف المنتج',
                  prefixIcon: Icon(Icons.description),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'يرجى إدخال وصف المنتج';
                    }
                    return null;
                  },
                ),

                verticalSpace(16),
                // Category Section (Read-only)
                _buildCategorySection(),

                verticalSpace(16),
                AuthFormField(
                  controller: _priceController,
                  hintText: 'أدخل سعر المنتج بالجنيه المصري',
                  labelText: 'سعر المنتج',
                  prefixIcon: Icon(Icons.attach_money),
                  suffixText: 'ج.م',
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'يرجى إدخال سعر المنتج';
                    }
                    if (double.tryParse(value) == null) {
                      return 'يرجى إدخال سعر صحيح';
                    }
                    if (double.parse(value) <= 0) {
                      return 'يجب أن يكون السعر أكبر من صفر';
                    }
                    return null;
                  },
                ),

                verticalSpace(32),
                Consumer<ProductProvider>(builder: (context, provider, child) {
                  if (provider.statusRequest == StatusRequest.loading) {
                    return Center(child: CircularProgressIndicator());
                  }
                  return MainButton(
                    title: 'حفظ التعديلات',
                    onPressed: () => _updateProduct(provider),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
