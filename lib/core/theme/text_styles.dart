import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  static TextStyle get _base => GoogleFonts.inter();

  // Headings
  static TextStyle h1 = _base.copyWith(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.platformTextPrimary,
    letterSpacing: -0.5,
  );

  static TextStyle h2 = _base.copyWith(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.platformTextPrimary,
    letterSpacing: -0.5,
  );

  static TextStyle h3 = _base.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.platformTextPrimary,
  );

  static TextStyle h4 = _base.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.platformTextPrimary,
  );

  // Body Text
  static TextStyle bodyLarge = _base.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.platformTextPrimary,
    height: 1.5,
  );

  static TextStyle bodyMedium = _base.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.platformTextSecondary,
    height: 1.5,
  );

  static TextStyle bodySmall = _base.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.platformTextSecondary,
    height: 1.4,
  );

  // Specials
  static TextStyle button = _base.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );

  static TextStyle caption = _base.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textDisabled,
  );

  static TextStyle price = _base.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.platformAccent,
  );
}
