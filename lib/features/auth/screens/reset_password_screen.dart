import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/styles/app_styles.dart';
import 'package:shebin_shop/core/widgets/auth_form_field.dart';
import 'package:shebin_shop/core/widgets/main_button.dart';
import 'package:shebin_shop/features/auth/provider/reset_password_provider.dart';
import 'package:shebin_shop/main.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, required this.email});
  final String email;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  var formKey = GlobalKey<FormState>();
  @override
  void dispose() {
    super.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ResetPasswordProvider(),
      child: Scaffold(
        appBar: AppBar(),
        // primary: false,
        body: Form(
          key: formKey,
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24).copyWith(bottom: 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppLogo(),
                verticalSpace(14),
                Text("تعيين كلمة مرور", style: AppStyles.black16W600),
                verticalSpace(5),
                Text(
                    "تم إعادة تعيين كلمة مرورك السابقة. يُرجى تعيين كلمة مرور جديدة لحسابك.",
                    style: AppStyles.black12w400),
                verticalSpace(40),
                AuthFormField(
                  controller: passwordController,
                  hintText: "كلمة المرور",
                  labelText: "كلمة المرور",
                  isPassword: true,
                  validator: (p0) {
                    if (p0!.isEmpty) {
                      return "ادخل كلمة المرور";
                    } else if (p0.length < 6) {
                      return "كلمة المرور يجب ان تكون على الاقل 6 حروف";
                    }
                    return null;
                  },
                ),
                verticalSpace(22),
                AuthFormField(
                    hintText: "تاكيد كلمة المرور",
                    labelText: "تاكيد كلمة المرور",
                    isPassword: true,
                    controller: confirmPasswordController,
                    validator: (p0) {
                      if (p0!.isEmpty) {
                        return "ادخل كلمة المرور";
                      } else if (p0.length < 6) {
                        return "كلمة المرور يجب ان تكون على الاقل 6 حروف";
                      } else if (p0 != passwordController.text) {
                        return "كلمة المرور غير متطابقة";
                      }
                      return null;
                    }),
                verticalSpace(40),
                Consumer<ResetPasswordProvider>(
                    builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return MainButton(
                      title: "تعيين ",
                      onPressed: () {
                        if (formKey.currentState!.validate()) {
                          provider.changePassword(
                            widget.email,
                            passwordController.text,
                            confirmPasswordController.text,
                          );
                        }
                      });
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
