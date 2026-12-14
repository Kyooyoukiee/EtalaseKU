import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/store.dart';

/// Ikon bulat-kotak untuk toko, bentuk ikonnya menyesuaikan jenis toko.
class StoreAvatar extends StatelessWidget {
  const StoreAvatar({super.key, required this.store, this.size = 56});

  final Store store;
  final double size;

  IconData get _icon {
    final k = store.kind.toLowerCase();
    if (k.contains('rajut')) return AppIcons.flower;
    if (k.contains('camilan')) return AppIcons.chef;
    if (k.contains('kopi')) return AppIcons.coffee;
    if (k.contains('fashion')) return AppIcons.shirt;
    return AppIcons.store;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(_icon, size: size * 0.48, color: AppColors.primary),
    );
  }
}
