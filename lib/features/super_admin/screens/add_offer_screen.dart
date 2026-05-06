// ignore_for_file: deprecated_member_use

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconly/iconly.dart';
import 'package:image_picker/image_picker.dart';
import 'package:modal_searchbox/modal_searchbox.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/constants/show_message.dart';
import 'package:shebin_shop/core/methods/handle_request_view.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/core/widgets/auth_form_field.dart';
import 'package:shebin_shop/core/widgets/main_button.dart';
import 'package:shebin_shop/features/super_admin/providers/admin_offers_provider.dart';

/// ═══════════════════════════════════════════════════════════════
/// ADD OFFER SCREEN - Premium Modern Design
/// Features: Beautiful image picker, styled form fields, date pickers
/// ═══════════════════════════════════════════════════════════════

class AddOfferScreen extends StatefulWidget {
  const AddOfferScreen({super.key});

  @override
  State<AddOfferScreen> createState() => _AddOfferScreenState();
}

class _AddOfferScreenState extends State<AddOfferScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _totalPriceController = TextEditingController();
  final TextEditingController _discountPercentageController =
      TextEditingController();
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();

  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _descriptionController.dispose();
    _totalPriceController.dispose();
    _discountPercentageController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      showErrorToast("خطأ في اختيار الصورة");
    }
  }

  Future<void> _selectDate(
      TextEditingController controller, String title) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2027),
      helpText: title,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primaryColor,
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      controller.text = "${picked.toLocal()}".split(' ')[0];
    }
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName مطلوب';
    }
    return null;
  }

  String? _validateNumber(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName مطلوب';
    }
    if (double.tryParse(value) == null) {
      return '$fieldName يجب أن يكون رقماً صحيحاً';
    }
    return null;
  }

  String? _validateDiscountPercentage(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'نسبة الخصم مطلوبة';
    }
    final discount = double.tryParse(value);
    if (discount == null) {
      return 'نسبة الخصم يجب أن تكون رقماً صحيحاً';
    }
    if (discount < 0 || discount > 100) {
      return 'نسبة الخصم يجب أن تكون بين 0 و 100';
    }
    return null;
  }

  void _submitOffer(AdminOffersProvider provider) {
    if (_formKey.currentState!.validate()) {
      if (_selectedImage == null) {
        showErrorToast("يجب اختيار الصوره");
        return;
      }

      if (provider.selectedShopId == null) {
        showErrorToast('يرجى اختيار المتجر');
        return;
      }

      if (provider.selectedProductId == null) {
        showErrorToast('يرجى اختيار المنتج');
        return;
      }

      if (_startDateController.text.isEmpty ||
          _endDateController.text.isEmpty) {
        showErrorToast('يرجى تحديد تاريخ البدء والانتهاء');
        return;
      }

      final startDate = DateTime.parse(_startDateController.text);
      final endDate = DateTime.parse(_endDateController.text);

      if (endDate.isBefore(startDate)) {
        showErrorToast('تاريخ الانتهاء يجب أن يكون بعد تاريخ البدء');
        return;
      }

      provider.addOffer(
        productId: provider.selectedProductId!,
        description: _descriptionController.text.trim(),
        imageurl: _selectedImage!.path,
        discountPercentage: _discountPercentageController.text.trim(),
        totalPrice: _totalPriceController.text.trim(),
        startDate: _startDateController.text,
        endDate: _endDateController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AdminOffersProvider()..getShops(),
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: _buildAppBar(),
        body: Consumer<AdminOffersProvider>(
          builder: (context, provider, c) {
            return handleRequestView(
              errorMessage: provider.errorMessage ?? "هناك مشكله ما",
              refresh: () => provider.getShops(),
              statusRequest: provider.statusRequest,
              body: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.all(20.w),
                        children: [
                          // Header Section
                          _buildHeaderSection(),
                          verticalSpace(20),

                          // Image Selection
                          _buildImagePicker(),
                          verticalSpace(20),

                          // Form Section Title
                          _buildSectionTitle('تفاصيل العرض', IconlyLight.paper),
                          verticalSpace(12),

                          // Description Field
                          _buildFormCard(
                            child: AuthFormField(
                              controller: _descriptionController,
                              hintText: "اكتب وصف العرض هنا...",
                              maxLines: 3,
                              validator: (value) =>
                                  _validateRequired(value, 'الوصف'),
                            ),
                          ),
                          verticalSpace(16),

                          // Price & Discount Row
                          Row(
                            children: [
                              Expanded(
                                child: _buildFormCard(
                                  child: AuthFormField(
                                    controller: _totalPriceController,
                                    hintText: "السعر الكلي",
                                    keyboardType: TextInputType.number,
                                    prefixIcon: Icon(
                                      Icons.attach_money_rounded,
                                      color: AppColors.primaryColor,
                                    ),
                                    validator: (value) =>
                                        _validateNumber(value, 'السعر'),
                                  ),
                                ),
                              ),
                              horizontalSpace(12),
                              Expanded(
                                child: _buildFormCard(
                                  child: AuthFormField(
                                    controller: _discountPercentageController,
                                    hintText: "نسبة الخصم %",
                                    keyboardType: TextInputType.number,
                                    prefixIcon: Icon(
                                      Icons.percent_rounded,
                                      color: AppColors.warningColor,
                                    ),
                                    validator: _validateDiscountPercentage,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          verticalSpace(20),

                          // Date Section Title
                          _buildSectionTitle(
                              'فترة العرض', IconlyLight.calendar),
                          verticalSpace(12),

                          // Date Fields Row
                          Row(
                            children: [
                              Expanded(
                                child: _buildFormCard(
                                  child: AuthFormField(
                                    controller: _startDateController,
                                    hintText: "تاريخ البدء",
                                    readOnly: true,
                                    onTap: () => _selectDate(
                                        _startDateController, 'تاريخ البدء'),
                                    validator: (value) =>
                                        _validateRequired(value, 'تاريخ البدء'),
                                    prefixIcon: Icon(
                                      IconlyLight.calendar,
                                      color: AppColors.successColor,
                                    ),
                                  ),
                                ),
                              ),
                              horizontalSpace(12),
                              Expanded(
                                child: _buildFormCard(
                                  child: AuthFormField(
                                    controller: _endDateController,
                                    hintText: "تاريخ الانتهاء",
                                    readOnly: true,
                                    onTap: () => _selectDate(
                                        _endDateController, 'تاريخ الانتهاء'),
                                    validator: (value) => _validateRequired(
                                        value, 'تاريخ الانتهاء'),
                                    prefixIcon: Icon(
                                      IconlyLight.calendar,
                                      color: AppColors.accentRose,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          verticalSpace(20),

                          // Shop & Product Section Title
                          _buildSectionTitle('المتجر والمنتج', IconlyLight.bag),
                          verticalSpace(12),

                          // Shop Selection
                          _buildFormCard(
                            child: ModalSearchbox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12.r),
                                color: Colors.transparent,
                              ),
                              padding: EdgeInsets.zero,
                              showLabel: false,
                              selectedValue:
                                  provider.selectedShop ?? "اختر المتجر",
                              label: "المتجر",
                              onChanged: (value) {
                                provider.updateSelectedShop(value);
                              },
                              list: provider.shops
                                  .map((e) => e.shopName!)
                                  .toList(),
                            ),
                          ),
                          verticalSpace(12),

                          // Product Selection
                          if (provider.selectedShopId != null)
                            _buildFormCard(
                              child: ModalSearchbox(
                                key: ValueKey(provider.selectedShopId),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12.r),
                                  color: Colors.transparent,
                                ),
                                padding: EdgeInsets.zero,
                                showLabel: false,
                                selectedValue:
                                    provider.selectedProduct ?? "اختر المنتج",
                                label: "المنتج",
                                onChanged: (value) {
                                  provider.updateSelectedProduct(value);
                                },
                                list: provider.getProductsForSelectedShop(),
                              ),
                            ),
                          verticalSpace(24),
                        ],
                      ),
                    ),

                    // Submit Button
                    _buildSubmitButton(provider),
                  ],
                ),
              ),
            );
          },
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
              Icons.local_offer_rounded,
              color: Colors.white,
              size: 20.sp,
            ),
          ),
          horizontalSpace(12),
          Text(
            "إضافة عرض جديد",
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.warningColor.withOpacity(0.1),
            AppColors.primaryColor.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppColors.warningColor.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColors.warningColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.stars_rounded,
              color: AppColors.warningColor,
              size: 28.sp,
            ),
          ),
          horizontalSpace(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'إنشاء عرض مميز',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkText,
                  ),
                ),
                verticalSpace(4),
                Text(
                  'أضف عرضاً جديداً لجذب المزيد من العملاء',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.greyColor,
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
      onTap: _pickImage,
      child: Container(
        height: 180.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.r),
          color: Colors.white,
          border: Border.all(
            color: _selectedImage == null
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
        child: _selectedImage == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      IconlyLight.image,
                      size: 36.sp,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  verticalSpace(12),
                  Text(
                    "إضافة صورة العرض",
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkText,
                    ),
                  ),
                  verticalSpace(4),
                  Text(
                    "اضغط لاختيار صورة من المعرض",
                    style: TextStyle(
                      fontSize: 12.sp,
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
                      _selectedImage!,
                      width: double.infinity,
                      height: 180.h,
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
                          _selectedImage = null;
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
                          EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.edit_rounded,
                            color: Colors.white,
                            size: 14.sp,
                          ),
                          horizontalSpace(6),
                          Text(
                            'تغيير',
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

  Widget _buildSubmitButton(AdminOffersProvider provider) {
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
      child: provider.isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryColor,
              ),
            )
          : MainButton(
              title: 'إضافة العرض',
              onPressed: () => _submitOffer(provider),
            ),
    );
  }
}
