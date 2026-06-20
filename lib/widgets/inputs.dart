import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";

import "../color_scheme.dart";

class AppTextFieldStyle {
  double? width;
  EdgeInsets? contentPadding;

  AppTextFieldStyle({this.width, this.contentPadding}) {
    width ??= 180.w;
    contentPadding ??= EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h);
  }
}

class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String placeholder;
  final String? helper;
  final String? errorMsg;
  final AppTextFieldStyle? style;
  final bool isPassword;

  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.placeholder,
    this.helper,
    this.errorMsg,
    this.style,
    this.isPassword = false,
  });

  @override
  Widget build(BuildContext context) {
    // Defaults
    AppTextFieldStyle style = this.style ?? AppTextFieldStyle();

    return Container(
      width: style.width,
      padding: EdgeInsets.all(0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: colorScheme.onSurface, fontSize: 14.sp),
          ),
          SizedBox(height: 4),
          TextField(
            controller: controller,
            obscureText: isPassword,
            style: TextStyle(color: colorScheme.onSurface, fontSize: 14.sp),
            decoration: InputDecoration(
              fillColor: colorScheme.secondaryFixed,
              filled: true,
              contentPadding: style.contentPadding,
              hintText: placeholder,
              hintStyle: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: .6),
                fontSize: 14.sp,
              ),
              helperText: helper,
              helperStyle: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: .6),
                fontSize: 12.sp,
              ),

              errorText: errorMsg,
              errorStyle: TextStyle(color: colorScheme.error, fontSize: 10.sp),

              // Enabled (normal) border style
              enabledBorder: UnderlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(5.r)),
                borderSide: BorderSide(
                  color: colorScheme.secondaryFixedDim,
                  width: 2.0,
                ),
              ),

              // Focused border style
              focusedBorder: UnderlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(5.r)),
                borderSide: BorderSide(
                  color: colorScheme.onSecondary,
                  width: 2.0,
                ),
              ),

              // Error border style
              errorBorder: UnderlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(5.r)),
                borderSide: BorderSide(color: colorScheme.error, width: 2.0),
              ),

              // Focused error border style
              focusedErrorBorder: UnderlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(5.r)),
                borderSide: BorderSide(
                  color: colorScheme.onSecondary,
                  width: 2.0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AppTextFormField extends StatelessWidget {
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final String label;
  final String placeholder;
  final String? helper;
  final String? errorMsg;
  final AppTextFieldStyle? style;
  final bool isPassword;

  const AppTextFormField({
    super.key,
    required this.controller,
    required this.label,
    required this.placeholder,
    this.validator,
    this.helper,
    this.errorMsg,
    this.style,
    this.isPassword = false,
  });

  @override
  Widget build(BuildContext context) {
    // Defaults
    AppTextFieldStyle style = this.style ?? AppTextFieldStyle();

    return Container(
      width: style.width,
      padding: EdgeInsets.all(0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: colorScheme.onSurface, fontSize: 14.sp),
          ),
          SizedBox(height: 4),
          TextFormField(
            controller: controller,
            validator: validator,
            obscureText: isPassword,
            style: TextStyle(color: colorScheme.onSurface, fontSize: 14.sp),
            decoration: InputDecoration(
              fillColor: colorScheme.secondaryFixed,
              filled: true,
              contentPadding: style.contentPadding,
              hintText: placeholder,
              hintStyle: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: .6),
                fontSize: 14.sp,
              ),
              helperText: helper,
              helperStyle: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: .6),
                fontSize: 12.sp,
              ),

              errorText: errorMsg,
              errorStyle: TextStyle(color: colorScheme.error, fontSize: 10.sp),

              // Enabled (normal) border style
              enabledBorder: UnderlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(5.r)),
                borderSide: BorderSide(
                  color: colorScheme.secondaryFixedDim,
                  width: 2.0,
                ),
              ),

              // Focused border style
              focusedBorder: UnderlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(5.r)),
                borderSide: BorderSide(
                  color: colorScheme.onSecondary,
                  width: 2.0,
                ),
              ),

              // Error border style
              errorBorder: UnderlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(5.r)),
                borderSide: BorderSide(color: colorScheme.error, width: 2.0),
              ),

              // Focused error border style
              focusedErrorBorder: UnderlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(5.r)),
                borderSide: BorderSide(
                  color: colorScheme.onSecondary,
                  width: 2.0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
