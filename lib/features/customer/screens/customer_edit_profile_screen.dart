// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/core/methods/handle_request_view.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/core/styles/app_styles.dart';
import 'package:shebin_shop/core/widgets/auth_form_field.dart';
import 'package:shebin_shop/core/widgets/main_button.dart';
import 'package:shebin_shop/features/customer/models/profile_modeld.dart';
import 'package:shebin_shop/features/customer/providers/profile_provider.dart';
import 'package:shebin_shop/features/customer/widgets/customer_app_bar.dart';

class CustomerEditProfileScreen extends StatelessWidget {
  const CustomerEditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ProfileProvider()..getProfileData(),
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(kToolbarHeight),
          child: CustomerAppBar(title: 'تعديل الملف الشخصي', isHome: false),
        ),
        body: Consumer<ProfileProvider>(builder: (context, provider, child) {
          return handleRequestView(
            statusRequest: provider.statusRequest,
            errorMessage: provider.errorMessage ?? "هناك مشكلة",
            refresh: () => provider.getProfileData(),
            body: RefreshIndicator(
              onRefresh: () async {
                await provider.getProfileData();
              },
              child: CustomerEditProfileBody(
                profileModel: provider.profileModel ?? ProfileModel(),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class CustomerEditProfileBody extends StatefulWidget {
  const CustomerEditProfileBody({
    super.key,
    required this.profileModel,
  });
  final ProfileModel profileModel;

  @override
  State<CustomerEditProfileBody> createState() =>
      _CustomerEditProfileBodyState();
}

class _CustomerEditProfileBodyState extends State<CustomerEditProfileBody> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneNumberController = TextEditingController();

  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneNumberController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _firstNameController.text = widget.profileModel.firstName ?? "";
    _lastNameController.text = widget.profileModel.lastName ?? "";
    _phoneNumberController.text = widget.profileModel.phoneNumber ?? "";
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });

        // Upload the image
        final provider = Provider.of<ProfileProvider>(context, listen: false);
        await provider.uploadProfilePhoto(imagePath: pickedFile.path);

        // Clear local selection if upload was successful
        if (provider.profileModel?.profilePhoto != null) {
          setState(() {
            _selectedImage = null;
          });
        }
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          padding: EdgeInsets.symmetric(vertical: 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors.lightGrey,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              verticalSpace(20),

              Text(
                "اختر صورة الملف الشخصي",
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkText,
                ),
              ),
              verticalSpace(20),

              // Camera option
              ListTile(
                leading: Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    Icons.camera_alt_rounded,
                    color: AppColors.primaryColor,
                    size: 24.sp,
                  ),
                ),
                title: Text(
                  "التقاط صورة",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkText,
                  ),
                ),
                subtitle: Text(
                  "استخدم الكاميرا لالتقاط صورة جديدة",
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.greyText,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),

              // Gallery option
              ListTile(
                leading: Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    Icons.photo_library_rounded,
                    color: AppColors.primaryColor,
                    size: 24.sp,
                  ),
                ),
                title: Text(
                  "اختر من المعرض",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkText,
                  ),
                ),
                subtitle: Text(
                  "اختر صورة من معرض الصور",
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.greyText,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),

              verticalSpace(16),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: EdgeInsets.all(20),
        children: [
          // Profile Photo Section
          _buildProfilePhotoSection(),
          verticalSpace(30),

          // Form Fields
          Text("الاسم الأول", style: AppStyles.black14W700),
          verticalSpace(6),
          AuthFormField(
              hintText: "أدخل الاسم الأول",
              keyboardType: TextInputType.name,
              controller: _firstNameController,
              validator: (p0) {
                if (p0!.isEmpty) {
                  return "يجب أن يكون الاسم غير فارغ";
                } else if (p0.length < 3) {
                  return "يجب أن يكون الاسم أكثر من 3 حروف";
                }
                return null;
              }),
          verticalSpace(20),
          Text("الاسم الثاني", style: AppStyles.black14W700),
          verticalSpace(6),
          AuthFormField(
            hintText: "أدخل الاسم الثاني",
            keyboardType: TextInputType.name,
            controller: _lastNameController,
            validator: (p0) {
              if (p0!.isEmpty) {
                return "يجب أن يكون الاسم غير فارغ";
              } else if (p0.length < 3) {
                return "يجب أن يكون الاسم أكثر من 3 حروف";
              }
              return null;
            },
          ),
          verticalSpace(20),
          Text("رقم الهاتف", style: AppStyles.black14W700),
          verticalSpace(6),
          AuthFormField(
            hintText: "أدخل رقم الهاتف",
            keyboardType: TextInputType.phone,
            controller: _phoneNumberController,
            validator: (p0) {
              if (p0!.isEmpty) {
                return "يجب أن يكون رقم الهاتف غير فارغ";
              } else if (p0.length < 11) {
                return "يجب أن يكون رقم الهاتف أكثر من 11 رقم";
              }
              return null;
            },
          ),
          verticalSpace(40),
          Consumer<ProfileProvider>(builder: (context, provider, child) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return MainButton(
                title: "تعديل",
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    provider.updateProfile(
                        firstName: _firstNameController.text,
                        lastName: _lastNameController.text,
                        phoneNumber: _phoneNumberController.text);
                  }
                });
          })
        ],
      ),
    );
  }

  Widget _buildProfilePhotoSection() {
    return Consumer<ProfileProvider>(
      builder: (context, provider, child) {
        final profilePhoto = provider.profileModel?.profilePhoto;
        final isUploading = provider.isUploadingPhoto;

        return Center(
          child: Column(
            children: [
              // Profile Photo
              Stack(
                children: [
                  // Photo Container
                  Container(
                    width: 120.w,
                    height: 120.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.primaryGradient,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryColor.withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(3.w),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: ClipOval(
                          child: _buildProfileImage(profilePhoto, isUploading),
                        ),
                      ),
                    ),
                  ),

                  // Edit Button
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: isUploading ? null : _showImagePickerOptions,
                      child: Container(
                        padding: EdgeInsets.all(10.w),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white,
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryColor.withOpacity(0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.camera_alt_rounded,
                          color: Colors.white,
                          size: 18.sp,
                        ),
                      ),
                    ),
                  ),

                  // Loading Overlay
                  if (isUploading)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black.withOpacity(0.5),
                        ),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 3,
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              verticalSpace(12),

              // User Name
              Text(
                "${widget.profileModel.firstName ?? ""} ${widget.profileModel.lastName ?? ""}",
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkText,
                ),
              ),

              verticalSpace(4),

              // Email
              Text(
                widget.profileModel.email ?? "",
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.greyText,
                ),
              ),

              verticalSpace(8),

              // Tap to change hint
              Text(
                "اضغط على الكاميرا لتغيير الصورة",
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.greyColor,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfileImage(String? profilePhoto, bool isUploading) {
    // Show selected image first (during upload preview)
    if (_selectedImage != null) {
      return Image.file(
        _selectedImage!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }

    // Show profile photo from server
    if (profilePhoto != null && profilePhoto.isNotEmpty) {
      return Image.network(
        profilePhoto,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                  : null,
              color: AppColors.primaryColor,
              strokeWidth: 2,
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return _buildDefaultAvatar();
        },
      );
    }

    // Default avatar
    return _buildDefaultAvatar();
  }

  Widget _buildDefaultAvatar() {
    return Container(
      color: AppColors.lightGrey,
      child: Icon(
        Icons.person_rounded,
        size: 60.sp,
        color: AppColors.greyColor,
      ),
    );
  }
}
