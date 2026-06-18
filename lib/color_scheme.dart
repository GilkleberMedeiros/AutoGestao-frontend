/**
 * 
 */

import 'package:flutter/material.dart';

class AppColors {
  static const darkerOcean = Color(0xFF04112D);
  static const darkOcean = Color(0xFF091D48);
  static const baseOcean = Color(0xFF132F6D);
  static const lightOcean = Color(0xFF264A99);
  static const lighterOcean = Color(0xFF476BB9);
  static const darkerEletric = Color(0xFFD0B621);
  static const darkEletric = Color(0xFFEDCD17);
  static const baseEletric = Color(0xFFF6D414);
  static const lightEletric = Color(0xFFFEE662);
  static const lighterEletric = Color(0xFFFAE98A);
  static const darkerGrey = Color(0xFF161B1D);
  static const darkGrey = Color(0xFF22292B);
  static const baseGrey = Color(0xFF394447);
  static const lightGrey = Color(0xFF4B585B);
  static const lighterGrey = Color(0xFF67787C);
  static const black = Color(0xFF0A0A0A);
  static const white = Color(0xFFF5F5F5);
}

const ColorScheme colorScheme = ColorScheme(
  brightness: Brightness.dark,
  surface: AppColors.darkerOcean,
  onSurface: AppColors.white,
  primary: AppColors.baseEletric,
  onPrimary: AppColors.black,
  secondary: AppColors.lighterOcean,
  onSecondary: AppColors.white,
  primaryContainer: AppColors.darkOcean,
  onPrimaryContainer: AppColors.white,
  primaryFixed: AppColors.darkerEletric,
  primaryFixedDim: AppColors.lighterGrey,
  secondaryFixed: AppColors.lightOcean,
  secondaryFixedDim: AppColors.baseOcean,
  error: Color(0xFFE04F4F),
  onError: AppColors.white,
  scrim: Color(0xFFAD3232),
);
