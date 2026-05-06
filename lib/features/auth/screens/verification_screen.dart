import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/styles/app_styles.dart';
import 'package:shebin_shop/core/widgets/auth_form_field.dart';
import 'package:shebin_shop/core/widgets/main_button.dart';
import 'package:shebin_shop/features/auth/provider/otp_provider.dart';
import 'package:shebin_shop/main.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key, required this.email});
  final String email;

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  TextEditingController textEditingController = TextEditingController();
  var formKey = GlobalKey<FormState>();
  @override
  void dispose() { 
    super.dispose();
    textEditingController.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => OtpProvider(),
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
                Text("التحقق من الرمز", style: AppStyles.black16W600),
                verticalSpace(5),
                Text(" لقد تم إرسال رمز المصادقة إلى  ${widget.email}",
                    style: AppStyles.black12w400),
                verticalSpace(40),
                AuthFormField(
                  controller: textEditingController,
                  hintText: "أدخل رمز التحقق",
                  labelText: "رمز التحقق",
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return "يرجى ادخال رمز التحقق";
                    }else if (value.length < 6) {
                      return "يرجى ادخال رمز التحقق صحيح";
                    }
                    return null;
                  },
                ),
                verticalSpace(40),
                Consumer<OtpProvider>(
                  builder: (context , provider , child) {
                    if(provider.isLoading){
                      return const Center(child: CircularProgressIndicator());
                    }
                    return MainButton(
                        title: "تأكيد",
                        onPressed: () {
                          if (formKey.currentState!.validate()) {
                            provider.verifyPasswordOtp(
                              widget.email,
                              textEditingController.text.trim(),
                            );
                          }
                        });
                  }
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
