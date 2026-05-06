import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/styles/app_styles.dart';
import 'package:shebin_shop/core/widgets/auth_form_field.dart';
import 'package:shebin_shop/core/widgets/main_button.dart';
import 'package:shebin_shop/features/customer/providers/change_password_provider.dart';
import 'package:shebin_shop/features/customer/widgets/customer_app_bar.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ChangePasswordProvider(),
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(kToolbarHeight),
          child: CustomerAppBar(title: "تغيير كلمه المرور", isHome: false),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 30),
            children: [
              Text("كلمة المرور الحالية", style: AppStyles.black14W700),
              verticalSpace(6),
              AuthFormField(
                hintText: "أدخل كلمة المرور الحالية",
                isPassword: true,
                validator: (p0) {
                  if (p0!.isEmpty) {
                    return "يجب أن تكون كلمة المرور غير فارغة";
                  } else if (p0.length < 6) {
                    return "يجب أن تكون كلمة المرور أكثر من 6 أحرف";
                  }
                  return null;
                },
                controller: _currentPasswordController,
              ),
              verticalSpace(20),
              Text("كلمة المرور الجديدة", style: AppStyles.black14W700),
              verticalSpace(6),
              AuthFormField(
                hintText: "أدخل كلمة المرور الجديدة",
                isPassword: true,
                validator: (p0) {
                  if (p0!.isEmpty) {
                    return "يجب أن تكون كلمة المرور غير فارغة";
                  } else if (p0.length < 6) {
                    return "يجب أن تكون كلمة المرور أكثر من 6 أحرف";
                  }
                  return null;
                },
                controller: _newPasswordController,
              ),
              verticalSpace(20),
              Text("تأكيد كلمة المرور الجديدة", style: AppStyles.black14W700),
              verticalSpace(6),
              AuthFormField(
                hintText: "أدخل كلمة المرور الجديدة",
                isPassword: true,
                validator: (p0) {
                  if (p0!.isEmpty) {
                    return "يجب أن تكون كلمة المرور غير فارغة";
                  } else if (p0.length < 6) {
                    return "يجب أن تكون كلمة المرور أكثر من 6 أحرف";
                  } else if (p0 != _newPasswordController.text) {
                    return "يجب أن تكون كلمة المرور متطابقة";
                  }
                  return null;
                },
                controller: _confirmPasswordController,
              ),
              verticalSpace(40),
              Consumer<ChangePasswordProvider>(
                  builder: (context, provider, child) {
                if (provider.isLoading) {
                  return Center(child: CircularProgressIndicator());
                }
                return MainButton(
                    title: "تغيير كلمة المرور",
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        provider.changePassword(
                          _currentPasswordController.text,
                          _newPasswordController.text,
                        );
                      }
                    });
              }),
            ],
          ),
        ),
      ),
    );
  }
}
