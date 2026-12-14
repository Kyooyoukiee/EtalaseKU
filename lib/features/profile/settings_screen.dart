import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/ui.dart';
import '../../shared/widgets/app_switch.dart';
import '../../shared/widgets/choice_sheet.dart';
import '../../shared/widgets/menu_tile.dart';
import '../../shared/widgets/screen_header.dart';
import 'settings_controller.dart';
import '../../core/network/connectivity_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _pickLanguage(BuildContext context) async {
    final v = await showChoiceSheet(
      context,
      title: 'Bahasa',
      selected: settingsController.language,
      options: const [
        ChoiceOption('Indonesia'),
        ChoiceOption('English', note: 'Segera hadir', enabled: false),
      ],
    );
    if (v != null) settingsController.setLanguage(v);
  }

  Future<void> _pickTheme(BuildContext context) async {
    final v = await showChoiceSheet(
      context,
      title: 'Tema tampilan',
      selected: settingsController.theme,
      options: const [
        ChoiceOption('Terang'),
        ChoiceOption('Gelap', note: 'Segera hadir', enabled: false),
        ChoiceOption('Ikuti sistem', note: 'Segera hadir', enabled: false),
      ],
    );
    if (v != null) settingsController.setTheme(v);
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus akun?'),
        content: const Text(
          'Akun dan datamu akan ditutup. Pesanan yang masih berjalan sebaiknya diselesaikan dulu.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Hapus akun',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    showMessage(context, 'Permintaan hapus akun dikirim (simulasi)');
    context.go(AppRoutes.login);
  }

  Widget _card(List<Widget> children) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(children: children),
  );

  Widget _switchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 24, color: AppColors.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTextStyles.caption.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
          AppSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(
              title: 'Pengaturan',
              fallbackRoute: AppRoutes.profile,
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: settingsController,
                builder: (context, child) {
                  final s = settingsController;

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    children: [
                      Text('Preferensi', style: AppTextStyles.h3),
                      const SizedBox(height: 12),
                      _card([
                        _switchTile(
                          icon: AppIcons.bell,
                          title: 'Notifikasi pesanan',
                          subtitle: 'Status pesanan dan pembayaran',
                          value: s.orderNotif,
                          onChanged: s.setOrderNotif,
                        ),
                        _switchTile(
                          icon: AppIcons.chat,
                          title: 'Notifikasi chat',
                          subtitle: 'Pesan baru dari toko dan pembeli',
                          value: s.chatNotif,
                          onChanged: s.setChatNotif,
                        ),
                        _switchTile(
                          icon: AppIcons.voucher,
                          title: 'Promo & rekomendasi',
                          subtitle: 'Kabar baik dari usaha lokal',
                          value: s.promoNotif,
                          onChanged: s.setPromoNotif,
                        ),
                      ]),
                      const SizedBox(height: 16),
                      _card([
                        MenuTile(
                          icon: AppIcons.languages,
                          title: 'Bahasa',
                          value: s.language,
                          onTap: () => _pickLanguage(context),
                        ),
                        const Divider(height: 1),
                        MenuTile(
                          icon: AppIcons.sun,
                          title: 'Tema tampilan',
                          value: s.theme,
                          onTap: () => _pickTheme(context),
                        ),
                      ]),
                      const SizedBox(height: 24),
                      Text('Privasi & informasi', style: AppTextStyles.h3),
                      const SizedBox(height: 12),
                      _card([
                        MenuTile(
                          icon: AppIcons.shield,
                          title: 'Privasi & keamanan',
                          subtitle: 'Kelola izin dan keamanan akun',
                          onTap: () => context.push(AppRoutes.info('privacy')),
                        ),
                        const Divider(height: 1),
                        MenuTile(
                          icon: AppIcons.fileText,
                          title: 'Syarat & Ketentuan',
                          onTap: () => context.push(AppRoutes.info('terms')),
                        ),
                        const Divider(height: 1),
                        MenuTile(
                          icon: AppIcons.info,
                          title: 'Tentang EtalaseKU',
                          onTap: () => context.push(AppRoutes.info('about')),
                        ),
                        const Divider(height: 1),
                        MenuTile(
                          icon: AppIcons.userX,
                          title: 'Hapus akun',
                          subtitle: 'Kelola data dan penutupan akun',
                          onTap: () => _deleteAccount(context),
                        ),
                      ]),
                      const SizedBox(height: 24),
                      Text('Demo', style: AppTextStyles.h3),
                      const SizedBox(height: 12),
                      _card([
                        MenuTile(
                          icon: AppIcons.wifiOff,
                          title: 'Simulasi koneksi terputus',
                          subtitle: 'Menampilkan layar koneksi terputus',
                          onTap: connectivityController.simulateOffline,
                        ),
                      ]),
                      const SizedBox(height: 20),
                      Center(
                        child: Text(
                          'EtalaseKU versi 1.0.0 · Dibuat untuk karya dan usaha lokal Indonesia.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.caption.copyWith(fontSize: 13),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
