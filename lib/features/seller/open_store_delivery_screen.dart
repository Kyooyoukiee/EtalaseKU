import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/ui.dart';
import '../../shared/widgets/app_switch.dart';
import '../../shared/widgets/bottom_action_bar.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/screen_header.dart';
import '../../shared/widgets/step_tag.dart';
import '../../shared/widgets/upload_box.dart';
import 'seller_controller.dart';

class OpenStoreDeliveryScreen extends StatefulWidget {
  const OpenStoreDeliveryScreen({super.key});

  @override
  State<OpenStoreDeliveryScreen> createState() =>
      _OpenStoreDeliveryScreenState();
}

class _OpenStoreDeliveryScreenState extends State<OpenStoreDeliveryScreen> {
  String? _error;
  bool _loading = false;

  Future<void> _activate(SellerStore s) async {
    final err = s.validate();
    setState(() => _error = err);

    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1)); // simulasi
    if (!mounted) return;
    sellerController.activateStore();
    showMessage(context, 'Toko aktif! Selamat berjualan.');
    context.go(AppRoutes.sellerDashboard);
  }

  Widget _card(String title, List<Widget> rows) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.title),
        const SizedBox(height: 6),
        ...rows,
      ],
    ),
  );

  Widget _row(
    IconData icon,
    String title,
    String? subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 24, color: AppColors.primary),
          const SizedBox(width: 14),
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
                if (subtitle != null)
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
    final s = sellerController.setup;

    if (s == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(
                title: 'Buka Toko',
                fallbackRoute: AppRoutes.profile,
              ),
              Expanded(
                child: EmptyState(
                  illustration: 'assets/illustrations/empty_orders.svg',
                  title: 'Sesi buka toko berakhir',
                  message: 'Isi informasi tokomu dulu dari awal ya.',
                  actionLabel: 'Mulai dari awal',
                  onAction: () => context.go(AppRoutes.openStore),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(
              title: 'Buka Toko',
              fallbackRoute: AppRoutes.openStore,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const StepTag('2 / 2 · PENGIRIMAN & PEMBAYARAN'),
                    const SizedBox(height: 14),
                    Text(
                      'Siap melayani pelanggan.',
                      style: AppTextStyles.h1.copyWith(fontSize: 26),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Pilih layanan yang tersedia di ${s.name}.',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _card('Metode penerimaan', [
                      _row(
                        AppIcons.store,
                        'Ambil di tempat',
                        'Pelanggan datang ke toko',
                        s.pickup,
                        (v) => setState(() => s.pickup = v),
                      ),
                      _row(
                        AppIcons.truck,
                        'Antar kurir',
                        'Kirim dalam kota Bandung',
                        s.courier,
                        (v) => setState(() => s.courier = v),
                      ),
                      _row(
                        AppIcons.cash,
                        'COD',
                        'Bayar saat pesanan diterima',
                        s.cod,
                        (v) => setState(() => s.cod = v),
                      ),
                    ]),
                    const SizedBox(height: 16),
                    _card('Pembayaran yang diterima', [
                      _row(
                        AppIcons.qrCode,
                        'QRIS',
                        null,
                        s.payQris,
                        (v) => setState(() => s.payQris = v),
                      ),
                      _row(
                        AppIcons.bank,
                        'Transfer Bank',
                        null,
                        s.payBank,
                        (v) => setState(() => s.payBank = v),
                      ),
                      _row(
                        AppIcons.wallet,
                        'E-Wallet',
                        null,
                        s.payEwallet,
                        (v) => setState(() => s.payEwallet = v),
                      ),
                      _row(
                        AppIcons.cash,
                        'COD / Bayar saat ambil',
                        null,
                        s.payCash,
                        (v) => setState(() => s.payCash = v),
                      ),
                    ]),
                    if (s.payQris) ...[
                      const SizedBox(height: 16),
                      UploadBox(
                        label: 'Unggah kode QRIS toko · PNG / JPG',
                        icon: AppIcons.imagePlus,
                        uploadedLabel: s.qrisUploaded
                            ? 'Kode QRIS terunggah · ketuk untuk mengganti'
                            : null,
                        onTap: () => setState(() {
                          s.qrisUploaded = true;
                          _error = null;
                        }),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Pastikan kode QRIS atas nama toko terbaca jelas.',
                        style: AppTextStyles.caption.copyWith(fontSize: 13),
                      ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.errorSoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          _error!,
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            BottomActionBar(
              child: PrimaryButton(
                label: 'Aktifkan Toko',
                isLoading: _loading,
                onPressed: () => _activate(s),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
