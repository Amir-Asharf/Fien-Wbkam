
import 'package:flutter/material.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/core/styles/app_styles.dart';

class AuthFormField extends StatefulWidget {
  const AuthFormField({
    super.key,
    required this.hintText,
    this.labelText,
    this.suffixIcon,
    this.isPassword = false,
    this.validator,
    this.keyboardType,
    this.controller,
    this.prefixIcon,
    this.onTap,
    this.readOnly,
    this.enabled, this.onChanged, this.maxLines, this.prefixText, this.suffixText,
  });
  final String hintText;
  final String? labelText;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final bool isPassword;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextEditingController? controller;
  final void Function()? onTap;
  final bool? readOnly;
  final bool? enabled;
  final void Function(String)? onChanged;
  final int? maxLines;
  final String? prefixText;
  final String? suffixText;


  @override
  State<AuthFormField> createState() => _AuthFormFieldState();
}

class _AuthFormFieldState extends State<AuthFormField> {
  bool obsecure = true;
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      
      maxLines:widget.isPassword ? 1 : widget.maxLines ,
      onChanged: widget.onChanged,
      onTap: widget.onTap,
      readOnly: widget.readOnly ?? false,
      enabled: widget.enabled ?? true,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      controller: widget.controller,
      validator: widget.validator,
      
      keyboardType: widget.keyboardType,
      obscureText: widget.isPassword ? obsecure : false,
      decoration: InputDecoration(
        suffixText: widget.suffixText,
        prefixText: widget.prefixText,
        hintText: widget.hintText,
        hintStyle: AppStyles.grey12W400,
        labelText: widget.labelText,
        labelStyle: AppStyles.grey12W400,
        // contentPadding: EdgeInsets.symmetric(
        //   horizontal: 15,
        //   vertical: 12,
        // ),
        prefixIcon: widget.prefixIcon,
        suffixIcon: widget.isPassword
            ? IconButton(
                onPressed: () {
                  setState(() {
                    obsecure = !obsecure;
                  });
                },
                icon: Icon(
                  obsecure == true
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.secondryClr,
                  size: 20,
                ))
            : Padding(
                padding: const EdgeInsets.all(12),
                child: widget.suffixIcon,
              ),
        border: OutlineInputBorder(
          borderSide: BorderSide(
            color: AppColors.borderColor,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: AppColors.borderColor,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: AppColors.borderColor,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        fillColor: AppColors.whiteColor,
        filled: true,
      ),
    );
  }
}
