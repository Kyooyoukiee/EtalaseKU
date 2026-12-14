import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';

/// Tombol kembali bulat. Kalau tidak ada halaman sebelumnya,
/// otomatis pindah ke [fallbackRoute].
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.fallbackRoute = AppRoutes.home});

  final String fallbackRoute;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(fallbackRoute);
        }
      },
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: const Center(child: Icon(AppIcons.back, size: 22)),
      ),
    );
  }
}