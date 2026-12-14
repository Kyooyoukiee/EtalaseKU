import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/ui.dart';
import '../../shared/widgets/bottom_action_bar.dart';
import '../../shared/widgets/countdown_text.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/screen_header.dart';
import 'checkout_controller.dart';
import 'widgets/checkout_stepper.dart';
import 'widgets/no_session.dart';
import 'widgets/qr_illustration.dart';

class QrisScreen extends StatefulWidget {
  const QrisScreen({super.key});

  @override
  State<QrisScreen> createState() => _QrisScreenState();
}

class _QrisScreenState extends State<QrisScreen> {
  bool _expired = false;
  bool _loading = false;

  Future<void> _paid() async {
    setState(() => _loading = true);
    await Future.delayed(
      const Duration(seconds: 1),
    ); // simulasi, belum ada server
    if (!mounted) return;
    checkout.placeOrder(paid: true);
    context.go(AppRoutes.checkoutSuccess);
  }

  @override
  Widget build(BuildContext context) {
    final s = checkout.session;
    if (s == null) return const NoCheckoutSession();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'Pembayaran QRIS'),
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 4, 24, 12),
              child: CheckoutStepper(current: 1),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                child: Column(
                  children: [
                    Text(
                      'Total pembayaran',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatRupiah(s.total),
                      style: AppTextStyles.price.copyWith(fontSize: 36),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: _expired
                            ? AppColors.errorSoft
                            : AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: _expired
                          ? Text(
                              'Waktu pembayaran habis',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.error,
                              ),
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Selesaikan dalam ',
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                                CountdownText(
                                  duration: const Duration(minutes: 15),
                                  onExpired: () =>
                                      setState(() => _expired = true),
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.primaryDark,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          Text('QRIS', style: AppTextStyles.h3),
                          const SizedBox(height: 12),
                          Opacity(
                            opacity: _expired ? 0.3 : 1,
                            child: QrIllustration(
                              seed: '${s.number}${s.total}',
                              size: 220,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'ETALASEKU · ${s.store.name.toUpperCase()}',
                            style: AppTextStyles.label,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Ilustrasi QR · tidak untuk transaksi',
                            style: AppTextStyles.caption.copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Scan QR dengan aplikasi bank atau e-wallet. Pastikan nama dan nominal sesuai.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    PrimaryButton(
                      label: 'Simpan QR',
                      icon: AppIcons.download,
                      outlined: true,
                      onPressed: () => showMessage(
                        context,
                        'QR ini hanya ilustrasi, jadi tidak bisa disimpan',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Pesanan #${s.number}', style: AppTextStyles.caption),
                  ],
                ),
              ),
            ),
            BottomActionBar(
              child: PrimaryButton(
                label: 'Saya Sudah Bayar',
                isLoading: _loading,
                onPressed: _expired ? null : _paid,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
