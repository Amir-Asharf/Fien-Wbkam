// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconly/iconly.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/constants/show_message.dart';
import 'package:shebin_shop/core/methods/handle_request_view.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/features/vendor/models/category_model.dart';
import 'package:shebin_shop/features/vendor/provider/shop_provider.dart';

/// ═══════════════════════════════════════════════════════════════
/// ADD SHOP SCREEN - Modern Premium Design
/// ═══════════════════════════════════════════════════════════════

class AddShopScreen extends StatefulWidget {
  const AddShopScreen({super.key});

  @override
  State<AddShopScreen> createState() => _AddShopScreenState();
}

class _AddShopScreenState extends State<AddShopScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _phoneController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _facebookController = TextEditingController();

  CategoryModel? selectedCategory;
  XFile? imageFile;

  pickImage() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        imageFile = image;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    _facebookController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ShopProvider()..getCategories(),
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Consumer<ShopProvider>(
          builder: (context, provider, child) {
            return handleRequestView(
              statusRequest: provider.statusRequest,
              errorMessage: provider.errorMessage ?? 'هناك مشكله ما',
              refresh: () => provider.getCategories(),
              body: _buildBody(provider),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(ShopProvider provider) {
    return Stack(
      children: [
        // Main Content
        SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              _buildHeader(),
              _buildForm(provider),
            ],
          ),
        ),

        // Bottom Button
        _buildBottomButton(provider),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20.w,
        MediaQuery.of(context).padding.top + 16.h,
        20.w,
        24.h,
      ),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32.r),
          bottomRight: Radius.circular(32.r),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back button row
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 44.w,
                  height: 44.w,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                    ),
                  ),
                  child: Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                    size: 22.sp,
                  ),
                ),
              ),
              horizontalSpace(16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'إضافة متجر جديد',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    verticalSpace(4),
                    Text(
                      'أدخل بيانات متجرك التجاري',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 13.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildForm(ShopProvider provider) {
    return Form(
      key: _formKey,
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Picker
            _buildImagePicker(),
            verticalSpace(24),

            // Shop Name
            _buildInputSection(
              title: 'اسم المتجر',
              icon: IconlyLight.home,
              child: _buildTextField(
                controller: _nameController,
                hint: 'أدخل اسم المتجر',
                validator: (value) => value == null || value.isEmpty
                    ? 'يرجى إدخال اسم المتجر'
                    : null,
              ),
            ),

            // Description
            _buildInputSection(
              title: 'وصف المتجر',
              icon: IconlyLight.document,
              child: _buildTextField(
                controller: _descriptionController,
                hint: 'أدخل وصف مختصر للمتجر',
                maxLines: 3,
                validator: (value) => value == null || value.isEmpty
                    ? 'يرجى إدخال وصف المتجر'
                    : null,
              ),
            ),

            // Category
            _buildInputSection(
              title: 'فئة المنتجات',
              icon: IconlyLight.category,
              child: _buildCategorySelector(provider),
            ),

            // Phone
            _buildInputSection(
              title: 'رقم الهاتف',
              icon: IconlyLight.call,
              child: _buildTextField(
                controller: _phoneController,
                hint: '01012345678',
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'يرجى إدخال رقم الهاتف';
                  } else if (value.length < 11) {
                    return 'يرجى إدخال رقم هاتف صحيح';
                  }
                  return null;
                },
              ),
            ),

            // WhatsApp
            _buildInputSection(
              title: 'رقم الواتساب',
              icon: IconlyLight.chat,
              iconColor: Colors.green,
              child: _buildTextField(
                controller: _whatsappController,
                hint: '01012345678',
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'يرجى إدخال رقم الواتساب';
                  } else if (value.length < 11) {
                    return 'يرجى إدخال رقم واتساب صحيح';
                  }
                  return null;
                },
              ),
            ),

            // Facebook
            _buildInputSection(
              title: 'رابط فيسبوك',
              icon: Icons.facebook_rounded,
              iconColor: Colors.blue,
              child: _buildTextField(
                controller: _facebookController,
                hint: 'https://facebook.com/yourpage',
                validator: (value) => value == null || value.isEmpty
                    ? 'يرجى إدخال رابط الفيسبوك'
                    : null,
              ),
            ),

            // Bottom spacing for button
            verticalSpace(100),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(IconlyLight.image, color: AppColors.primaryColor, size: 20.sp),
            horizontalSpace(8),
            Text(
              'صورة المتجر',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.darkText,
              ),
            ),
          ],
        ),
        verticalSpace(12),
        GestureDetector(
          onTap: pickImage,
          child: Container(
            width: double.infinity,
            height: 180.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: imageFile != null
                    ? AppColors.primaryColor.withOpacity(0.5)
                    : AppColors.lightGrey,
                width: 2,
                strokeAlign: BorderSide.strokeAlignInside,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: imageFile == null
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
                          IconlyLight.camera,
                          size: 32.sp,
                          color: AppColors.primaryColor,
                        ),
                      ),
                      verticalSpace(12),
                      Text(
                        'اضغط لإضافة صورة المتجر',
                        style: TextStyle(
                          color: AppColors.greyColor,
                          fontSize: 14.sp,
                        ),
                      ),
                      verticalSpace(4),
                      Text(
                        'الحجم الموصى به: 500x500 px',
                        style: TextStyle(
                          color: AppColors.greyMedium,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  )
                : Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18.r),
                        child: Image.file(
                          File(imageFile!.path),
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      ),
                      Positioned(
                        top: 10.h,
                        right: 10.w,
                        child: GestureDetector(
                          onTap: pickImage,
                          child: Container(
                            padding: EdgeInsets.all(8.w),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.edit_rounded,
                              color: AppColors.primaryColor,
                              size: 20.sp,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildInputSection({
    required String title,
    required IconData icon,
    required Widget child,
    Color? iconColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: iconColor ?? AppColors.primaryColor, size: 20.sp),
            horizontalSpace(8),
            Text(
              title,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.darkText,
              ),
            ),
          ],
        ),
        verticalSpace(12),
        child,
        verticalSpace(20),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(
        fontSize: 14.sp,
        color: AppColors.darkText,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: AppColors.greyMedium,
          fontSize: 14.sp,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: BorderSide(color: AppColors.lightGrey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: BorderSide(color: AppColors.lightGrey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: BorderSide(color: AppColors.primaryColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: BorderSide(color: AppColors.accentRose),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.r),
          borderSide: BorderSide(color: AppColors.accentRose, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildCategorySelector(ShopProvider provider) {
    return GestureDetector(
      onTap: () => _showCategoryDialog(provider.categories),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: selectedCategory != null
                ? AppColors.primaryColor.withOpacity(0.5)
                : AppColors.lightGrey,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                selectedCategory?.categoryName ?? 'اختر الفئة',
                style: TextStyle(
                  color: selectedCategory != null
                      ? AppColors.darkText
                      : AppColors.greyMedium,
                  fontSize: 14.sp,
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.all(6.w),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.primaryColor,
                size: 20.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCategoryDialog(List<CategoryModel> categories) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              margin: EdgeInsets.only(top: 12.h),
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.lightGrey,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),

            // Title
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(
                      IconlyLight.category,
                      color: AppColors.primaryColor,
                      size: 22.sp,
                    ),
                  ),
                  horizontalSpace(12),
                  Text(
                    'اختر الفئة',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkText,
                    ),
                  ),
                ],
              ),
            ),

            Divider(height: 1, color: AppColors.lightGrey),

            // Categories List
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.all(16.w),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final isSelected = selectedCategory?.id == category.id;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedCategory = category;
                      });
                      Navigator.pop(context);
                    },
                    child: Container(
                      margin: EdgeInsets.only(bottom: 10.h),
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryColor.withOpacity(0.1)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primaryColor
                              : AppColors.lightGrey,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44.w,
                            height: 44.w,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primaryColor
                                  : AppColors.lightGrey,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Icon(
                              Icons.category_rounded,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.greyColor,
                              size: 22.sp,
                            ),
                          ),
                          horizontalSpace(14),
                          Expanded(
                            child: Text(
                              category.categoryName ?? '',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: isSelected
                                    ? AppColors.primaryColor
                                    : AppColors.darkText,
                              ),
                            ),
                          ),
                          if (isSelected)
                            Container(
                              padding: EdgeInsets.all(4.w),
                              decoration: BoxDecoration(
                                color: AppColors.primaryColor,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 16.sp,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomButton(ShopProvider provider) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: provider.isLoading
              ? Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryColor,
                  ),
                )
              : ElevatedButton(
                  onPressed: () => _submitForm(provider),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_business_rounded, size: 22.sp),
                      horizontalSpace(10),
                      Text(
                        'إضافة المتجر',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  void _submitForm(ShopProvider provider) async {
    if (_formKey.currentState!.validate()) {
      if (selectedCategory == null) {
        showErrorToast('يرجى اختيار فئة');
      } else if (imageFile == null) {
        showErrorToast('يرجى اختيار صورة المتجر');
      } else {
        await provider.addShop(
          shopName: _nameController.text,
          shopDetails: _descriptionController.text,
          shopImage: imageFile!.path,
          mainCategoryId: selectedCategory!.id!,
          phoneNumber: _phoneController.text,
          whatsNumber: _whatsappController.text,
          facebookLink: _facebookController.text,
        );
      }
    }
  }
}
