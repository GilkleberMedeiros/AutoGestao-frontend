import "package:flutter/material.dart";

import "package:flutter_screenutil/flutter_screenutil.dart";

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Text(
              "Dashboard",
              style: TextStyle(fontSize: 42.sp, color: colorScheme.onSurface),
            ),
          ),
        ),
      ),
    );
  }
}
