import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/ui.dart';
import '../../shared/widgets/icon_action.dart';
import '../../shared/widgets/menu_tile.dart';
import '../../shared/widgets/profile_avatar.dart';
import '../../shared/widgets/segmented_toggle.dart';
import '../seller/seller_controller.dart';
import 'logout.dart';
import 'profile_controller.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  /// Sudah punya toko -> dashboard. Belum -> mulai buka toko.
  void _openSeller(BuildContext context) {
    if (sellerController.hasStore) {
      context.go(AppRoutes.sellerDashboard);
    } else {
      context.push(AppRoutes.openStore);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: Listenable.merge([profileController, sellerController]),
        builder: (context, child) {
          final p = profileController;
          final store = sellerController.store;

          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              Row(
                children: [
                  Expanded(child: Text('Profil', style: AppTextStyles.h1)),
                  IconAction(
                    icon: AppIcons.settings,
                    onTap: () => context.push(AppRoutes.settings),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SegmentedToggle(
                labels: const ['Mode Pembeli', 'Mode Penjual'],
                icons: const [AppIcons.cart, AppIcons.store],
                selected: 0,
                onChanged: (i) {
                  if (i == 1) _openSeller(context);
                },
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const ProfileAvatar(),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          style: AppTextStyles.h2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          p.email,
                          style: AppTextStyles.caption.copyWith(fontSize: 13),
                        ),
                        Text(
                          p.phone,
                          style: AppTextStyles.caption.copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => _openSeller(context),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primaryTint),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        AppIcons.store,
                        size: 28,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              store == null
                                  ? 'Punya karya? Buka toko, yuk!'
                                  : 'Toko ${store.name} aktif',
                              style: AppTextStyles.title.copyWith(
                                fontSize: 15,
                                color: AppColors.primaryDark,
                              ),
                            ),
                            Text(
                              store == null
                                  ? 'Aktifkan Mode Penjual dari akun yang sama.'
                                  : 'Buka Mode Penjual untuk mengelola produk dan pesanan.',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        AppIcons.chevronRight,
                        size: 20,
                        color: AppColors.primaryDark,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              MenuTile(
                icon: AppIcons.orders,
                title: 'Pesanan Saya',
                onTap: () => context.go(AppRoutes.orders),
              ),
              MenuTile(
                icon: AppIcons.heart,
                title: 'Favorit',
                onTap: () => context.push(AppRoutes.favorites),
              ),
              MenuTile(
                icon: AppIcons.pin,
                title: 'Alamat Tersimpan',
                onTap: () => context.push(AppRoutes.addresses),
              ),
              MenuTile(
                icon: AppIcons.creditCard,
                title: 'Metode Pembayaran',
                onTap: () => showMessage(
                  context,
                  'Metode bayar dipilih saat checkout. Penyimpanan kartu belum tersedia',
                ),
              ),
              MenuTile(
                icon: AppIcons.voucher,
                title: 'Voucher',
                onTap: () => context.push(AppRoutes.vouchers),
              ),
              const Divider(height: 24),
              MenuTile(
                icon: AppIcons.userPen,
                title: 'Edit Profil',
                onTap: () => context.push(AppRoutes.editProfile),
              ),
              MenuTile(
                icon: AppIcons.settings,
                title: 'Pengaturan',
                onTap: () => context.push(AppRoutes.settings),
              ),
              MenuTile(
                icon: AppIcons.helpCircle,
                title: 'Bantuan',
                onTap: () => context.push(AppRoutes.help),
              ),
              MenuTile(
                icon: AppIcons.logout,
                title: 'Keluar',
                onTap: () => confirmLogout(context),
              ),
            ],
          );
        },
      ),
    );
  }
}
