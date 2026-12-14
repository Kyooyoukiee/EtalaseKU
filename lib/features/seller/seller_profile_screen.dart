import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/menu_tile.dart';
import '../../shared/widgets/profile_avatar.dart';
import '../../shared/widgets/segmented_toggle.dart';
import '../profile/logout.dart';
import '../profile/profile_controller.dart';

class SellerProfileScreen extends StatelessWidget {
  const SellerProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: profileController,
        builder: (context, child) {
          final p = profileController;

          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              Text(
                'MODE PENJUAL',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                ),
              ),
              Text('Profil', style: AppTextStyles.h1),
              const SizedBox(height: 12),
              SegmentedToggle(
                labels: const ['Mode Pembeli', 'Mode Penjual'],
                icons: const [AppIcons.cart, AppIcons.store],
                selected: 1,
                onChanged: (i) {
                  if (i == 0) context.go(AppRoutes.home);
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
              const SizedBox(height: 12),
              MenuTile(
                icon: AppIcons.dashboard,
                title: 'Dashboard Toko',
                onTap: () => context.go(AppRoutes.sellerDashboard),
              ),
              MenuTile(
                icon: AppIcons.bag,
                title: 'Produk Saya',
                onTap: () => context.go(AppRoutes.sellerProducts),
              ),
              MenuTile(
                icon: AppIcons.orders,
                title: 'Pesanan Masuk',
                onTap: () => context.go(AppRoutes.sellerOrders),
              ),
              MenuTile(
                icon: AppIcons.wallet,
                title: 'Saldo',
                onTap: () => context.push(AppRoutes.sellerWallet),
              ),
              MenuTile(
                icon: AppIcons.store,
                title: 'Pengaturan Toko',
                onTap: () => context.push(AppRoutes.sellerSettings),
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
