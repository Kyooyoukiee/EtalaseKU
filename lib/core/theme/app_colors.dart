import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFFF97316);
  static const Color primaryDark = Color(0xFFEA580C);
  static const Color primaryLight = Color(0xFFFB923C);
  static const Color primarySoft = Color(0xFFFFF4EB);
  static const Color primaryTint = Color(0xFFFFEDD5);

  // Aksen
  static const Color success = Color(0xFF16A34A);
  static const Color successSoft = Color(0xFFE8FAEF);
  static const Color error = Color(0xFFDC2626);
  static const Color errorSoft = Color(0xFFFEECEC);

  // Netral
  static const Color background = Color(0xFFFCFCFC);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE9ECEF);
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textHint = Color(0xFF9CA3AF);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [primaryLight, primary],
  );
}