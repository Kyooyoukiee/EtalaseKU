import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/order.dart';
import '../../shared/widgets/bottom_action_bar.dart';
import '../../shared/widgets/order_line_tile.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/screen_header.dart';
import 'checkout_controller.dart';
import 'widgets/checkout_stepper.dart';
import 'widgets/no_session.dart';
import 'widgets/order_summary.dart';

/// Konfirmasi untuk pesanan yang dibayar nanti (bayar di toko atau COD).
class ConfirmOrderScreen extends StatefulWidget {
  const ConfirmOrderScreen({super.key});

  @override
  State<ConfirmOrderScreen> createState() => _ConfirmOrderScreenState();
}

class _ConfirmOrderScreenState extends State<ConfirmOrderScreen> {
  bool _loading = false;

  Future<void> _place() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 800)); // simulasi
    if (!mounted) return;
    checkout.placeOrder(paid: false);
    context.go(AppRoutes.checkoutSuccess);
  }

  Widget _infoRow(IconData icon, String title, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Icon(icon, size: 24, color: AppColors.primary),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.title.copyWith(fontSize: 15)),
              Text(value, style: AppTextStyles.caption.copyWith(fontSize: 13)),
            ],
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s = checkout.session;
    if (s == null) return const NoCheckoutSession();

    final isPickup = s.delivery == DeliveryMethod.pickup;
    final distance = s.store.distanceKm.toString().replaceAll('.', ',');

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'Konfirmasi Pesanan'),
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 4, 24, 12),
              child: CheckoutStepper(current: 1),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.primaryTint),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isPickup ? AppIcons.store : AppIcons.cash,
                            size: 26,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.payment.label,
                                  style: AppTextStyles.title.copyWith(
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  'Siapkan uang tunai ${formatRupiah(s.total)}',
                                  style: AppTextStyles.caption,
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            AppIcons.checkCircle,
                            size: 24,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      isPickup
                          ? 'Ambil dekat, bayar di toko.'
                          : 'Terima di rumah, bayar ke kurir.',
                      style: AppTextStyles.h1.copyWith(fontSize: 26),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Pesanan disiapkan setelah dikonfirmasi penjual. Kamu belum perlu membayar sekarang.',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.store.name,
                            style: AppTextStyles.title.copyWith(fontSize: 15),
                          ),
                          const SizedBox(height: 12),
                          for (final line in s.lines) ...[
                            OrderLineTile(line: line),
                            const SizedBox(height: 8),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: isPickup
                            ? [
                                _infoRow(
                                  AppIcons.pin,
                                  'Lokasi pengambilan',
                                  '${s.store.address} · $distance km',
                                ),
                                _infoRow(
                                  AppIcons.clock,
                                  'Waktu pengambilan',
                                  s.pickupSlot,
                                ),
                              ]
                            : [
                                _infoRow(
                                  AppIcons.pin,
                                  'Alamat tujuan',
                                  s.address.fullAddress,
                                ),
                                _infoRow(
                                  AppIcons.clock,
                                  'Estimasi tiba',
                                  'Hari ini, setelah dikonfirmasi penjual',
                                ),
                              ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    OrderSummary(session: s),
                    const SizedBox(height: 12),
                    Text(
                      isPickup
                          ? 'Bayar tunai langsung di toko saat mengambil pesananmu.'
                          : 'Untuk COD, pesanan diantar ke alamatmu dan dibayar tunai kepada kurir saat diterima.',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ),
            BottomActionBar(
              child: PrimaryButton(
                label: 'Buat Pesanan',
                isLoading: _loading,
                onPressed: _place,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
