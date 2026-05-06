// ignore_for_file: deprecated_member_use

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconly/iconly.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/constants/show_message.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/methods/status_request.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/core/widgets/auth_form_field.dart';
import 'package:shebin_shop/core/widgets/custom_drop_down.dart';
import 'package:shebin_shop/core/widgets/main_button.dart';
import 'package:shebin_shop/features/vendor/models/shop_model.dart';
import 'package:shebin_shop/features/vendor/provider/product_provider.dart';

/// ═══════════════════════════════════════════════════════════════
/// ADD PRODUCT SCREEN - Premium Modern Design
/// Features: Beautiful image picker, styled form fields, category dropdown
/// ═══════════════════════════════════════════════════════════════

class AddProductScreen extends StatefulWidget {
  final ShopModel shop;

  const AddProductScreen({
    super.key,
    required this.shop,
  });

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();

  String _selectedCategory = "";
  XFile? pickedImage;
  int? selectedCategoryId;

  List<String> get shopCategories {
    return widget.shop.categories!.map((category) => category.name!).toList();
  }

  void pickImage() async {
    XFile? image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        pickedImage = image;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _saveProduct(ProductProvider provider) {
    if (_formKey.currentState!.validate()) {
      if (pickedImage == null) {
        showErrorToast('يرجى اختيار صورة المنتج');
      } else if (selectedCategoryId == null) {
        showErrorToast('يرجى اختيار فئة المنتج');
      } else {
        provider.addProduct(
          productName: _nameController.text,
          productDetails: _descriptionController.text,
          productPrice: _priceController.text,
          categoryId: selectedCategoryId!,
          shopId: widget.shop.id!,
          imagePath: pickedImage!.path,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ProductProvider(),
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: _buildAppBar(),
        body: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Shop Info Header
                      _buildShopHeader(),
                      verticalSpace(24),

                      // Product Image Section
                      _buildImagePicker(),
                      verticalSpace(24),

                      // Form Section Title
                      _buildSectionTitle('معلومات المنتج', IconlyLight.paper),
                      verticalSpace(12),

                      // Product Name Field
                      _buildFormCard(
                        child: AuthFormField(
                          controller: _nameController,
                          hintText: 'أدخل اسم المنتج',
                          labelText: 'اسم المنتج',
                          prefixIcon: Icon(
                            IconlyLight.bag,
                            color: AppColors.primaryColor,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'يرجى إدخال اسم المنتج';
                            }
                            return null;
                          },
                        ),
                      ),
                      verticalSpace(16),

                      // Description Field
                      _buildFormCard(
                        child: AuthFormField(
                          controller: _descriptionController,
                          maxLines: 3,
                          hintText: 'أدخل وصف تفصيلي للمنتج',
                          labelText: 'وصف المنتج',
                          prefixIcon: Icon(
                            IconlyLight.paper,
                            color: AppColors.accentTeal,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'يرجى إدخال وصف المنتج';
                            }
                            return null;
                          },
                        ),
                      ),
                      verticalSpace(20),

                      // Category Section Title
                      _buildSectionTitle('الفئة والسعر', IconlyLight.category),
                      verticalSpace(12),

                      // Category Dropdown
                      _buildFormCard(
                        child: CustomDropDown(
                          cityOptions: shopCategories,
                          selectedCity: _selectedCategory,
                          hintText: "اختر فئة المنتج",
                          labelText: 'فئة المنتج',
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'يرجى اختيار فئة المنتج';
                            }
                            return null;
                          },
                          onChanged: (newValue) {
                            setState(() {
                              _selectedCategory = newValue!;
                              selectedCategoryId = widget.shop.categories!
                                  .firstWhere(
                                      (category) => category.name == newValue)
                                  .id;
                            });
                          },
                        ),
                      ),
                      verticalSpace(16),

                      // Price Field
                      _buildFormCard(
                        child: AuthFormField(
                          controller: _priceController,
                          hintText: 'أدخل سعر المنتج',
                          labelText: 'سعر المنتج',
                          prefixIcon: Icon(
                            Icons.attach_money_rounded,
                            color: AppColors.successColor,
                          ),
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
                      ),
                      verticalSpace(32),
                    ],
                  ),
                ),
              ),

              // Submit Button
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: AppColors.primaryColor,
      foregroundColor: Colors.white,
      title: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              IconlyBold.bag_2,
              color: Colors.white,
              size: 20.sp,
            ),
          ),
          horizontalSpace(12),
          Text(
            'إضافة منتج جديد',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShopHeader() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.accentTeal.withOpacity(0.1),
            AppColors.primaryColor.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppColors.accentTeal.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          // Shop Logo
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              color: Colors.white,
              border: Border.all(
                color: AppColors.borderColor,
              ),
            ),
            child: widget.shop.logoUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: Image.network(
                      widget.shop.logoUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.store_rounded,
                          size: 28.sp,
                          color: AppColors.primaryColor,
                        );
                      },
                    ),
                  )
                : Icon(
                    Icons.store_rounded,
                    size: 28.sp,
                    color: AppColors.primaryColor,
                  ),
          ),
          horizontalSpace(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'إضافة منتج إلى',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.greyColor,
                  ),
                ),
                verticalSpace(2),
                Text(
                  widget.shop.name ?? 'المتجر',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkText,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: AppColors.accentTeal.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  IconlyBold.bag_2,
                  color: AppColors.accentTeal,
                  size: 14.sp,
                ),
                horizontalSpace(4),
                Text(
                  '${widget.shop.totalProducts ?? 0} منتج',
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.accentTeal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: pickImage,
      child: Container(
        height: 200.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.r),
          color: Colors.white,
          border: Border.all(
            color: pickedImage == null
                ? AppColors.borderColor
                : AppColors.primaryColor.withOpacity(0.3),
            width: 2,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: pickedImage == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.add_photo_alternate_rounded,
                      size: 40.sp,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  verticalSpace(16),
                  Text(
                    "إضافة صورة المنتج",
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkText,
                    ),
                  ),
                  verticalSpace(6),
                  Text(
                    "اضغط لاختيار صورة من المعرض",
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: AppColors.greyColor,
                    ),
                  ),
                ],
              )
            : Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18.r),
                    child: Image.file(
                      File(pickedImage!.path),
                      width: double.infinity,
                      height: 200.h,
                      fit: BoxFit.cover,
                    ),
                  ),
                  // Remove Button
                  Positioned(
                    top: 12,
                    right: 12,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          pickedImage = null;
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: AppColors.accentRose,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accentRose.withOpacity(0.4),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 18.sp,
                        ),
                      ),
                    ),
                  ),
                  // Change Button
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.camera_alt_rounded,
                            color: Colors.white,
                            size: 14.sp,
                          ),
                          horizontalSpace(6),
                          Text(
                            'تغيير الصورة',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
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

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: AppColors.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(
            icon,
            color: AppColors.primaryColor,
            size: 18.sp,
          ),
        ),
        horizontalSpace(10),
        Text(
          title,
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.darkText,
          ),
        ),
      ],
    );
  }

  Widget _buildFormCard({required Widget child}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 15,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Consumer<ProductProvider>(
        builder: (context, provider, child) {
          if (provider.statusRequest == StatusRequest.loading) {
            return Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryColor,
              ),
            );
          }
          return MainButton(
            title: 'إضافة المنتج',
            onPressed: () => _saveProduct(provider),
          );
        },
      ),
    );
  }
}
