import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  // Tanpa fontFamily: Flutter memakai font bawaan perangkat
  // (Roboto di Android, San Francisco di iOS).
  static TextStyle get _base => const TextStyle(color: AppColors.textPrimary);

  static TextStyle get h1 =>
      _base.copyWith(fontSize: 28, fontWeight: FontWeight.w700, height: 1.25);
  static TextStyle get h2 =>
      _base.copyWith(fontSize: 22, fontWeight: FontWeight.w700, height: 1.3);
  static TextStyle get h3 =>
      _base.copyWith(fontSize: 18, fontWeight: FontWeight.w700);
  static TextStyle get title =>
      _base.copyWith(fontSize: 16, fontWeight: FontWeight.w600);
  static TextStyle get body =>
      _base.copyWith(fontSize: 14, fontWeight: FontWeight.w400, height: 1.5);
  static TextStyle get bodyMedium =>
      _base.copyWith(fontSize: 14, fontWeight: FontWeight.w500);
  static TextStyle get caption => _base.copyWith(
    fontSize: 12,
    color: AppColors.textSecondary,
    fontWeight: FontWeight.w400,
  );
  static TextStyle get label =>
      _base.copyWith(fontSize: 13, fontWeight: FontWeight.w600);
  static TextStyle get price => _base.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.primaryDark,
  );
  static TextStyle get button => const TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );
}
