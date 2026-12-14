import 'package:material_ui/material_ui.dart';

class AppShadows {
  AppShadows._();

  /// Bayangan halus untuk kartu dan bottom nav.
  static const List<BoxShadow> soft = [
    BoxShadow(color: Color(0x0A1F2937), blurRadius: 4, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0F1F2937), blurRadius: 16, offset: Offset(0, 6)),
  ];

  /// Bayangan oranye di bawah tombol utama.
  static const List<BoxShadow> button = [
    BoxShadow(color: Color(0x40F97316), blurRadius: 16, offset: Offset(0, 6)),
  ];
}