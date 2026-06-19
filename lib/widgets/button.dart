import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import "../color_scheme.dart";

class AppButton extends StatefulWidget {
  final Widget content;
  final void Function()? onPressed;
  final String style;
  final EdgeInsets? padding;

  AppButton({
    super.key,
    this.style = "primary",
    this.padding,
    this.content = const Text("Confirmar"),
    this.onPressed,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    EdgeInsets padding =
        widget.padding ?? EdgeInsets.symmetric(horizontal: 15.w, vertical: 8.h);

    return GestureDetector(
      onTap: widget.onPressed,
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      child: DecoratedBox(
        decoration: _getStyle(widget.style),
        child: Padding(padding: padding, child: widget.content),
      ),
    );
  }

  BoxDecoration _getStyle(String style) {
    switch (style) {
      case "primary":
        return _buildStyle(
          _isPressed ? AppColors.darkerEletric : AppColors.baseEletric,
          _isPressed ? colorScheme.primaryFixedDim : colorScheme.primaryFixed,
        );
      case "secondary":
        return _buildStyle(
          _isPressed ? AppColors.lightOcean : AppColors.lighterOcean,
          _isPressed
              ? colorScheme.secondaryFixedDim
              : colorScheme.secondaryFixed,
        );
      default:
        return _buildStyle(
          _isPressed ? AppColors.darkerEletric : AppColors.baseEletric,
          _isPressed ? colorScheme.primaryFixedDim : colorScheme.primaryFixed,
        );
    }
  }

  BoxDecoration _buildStyle(Color bgColor, Color borderColor) {
    return BoxDecoration(
      color: bgColor,
      border: Border(bottom: BorderSide(color: borderColor, width: 2.0)),
      borderRadius: BorderRadius.circular(5),
    );
  }
}
