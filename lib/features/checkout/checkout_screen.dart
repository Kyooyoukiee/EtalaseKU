import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/order.dart';
import '../../shared/widgets/app_chip.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/bottom_action_bar.dart';
import '../../shared/widgets/info_box.dart';
import '../../shared/widgets/order_line_tile.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/screen_header.dart';
import 'checkout_controller.dart';
import 'widgets/checkout_stepper.dart';
import 'widgets/no_session.dart';
import 'widgets/order_summary.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  late final _note = TextEditingController(text: checkout.session?.note ?? '');

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  String _deliveryInfo(CheckoutSession s) => switch (s.delivery) {
    DeliveryMethod.pickup =>
      '${s.store.name} · ${s.store.address} · Ambil ${s.pickupSlot} · Gratis',
    DeliveryMethod.courier =>
      'Dikirim kurir ke alamatmu · estimasi hari ini · ${formatRupiah(s.shippingFee)}',
    DeliveryMethod.cod =>
      'Dikirim kurir ke alamatmu · bayar tunai saat diterima · ${formatRupiah(s.shippingFee)}',
  };

  void _next(CheckoutSession s) {
    s.note = _note.text;
    if (s.delivery == DeliveryMethod.cod) {
      context.push(AppRoutes.checkoutConfirm);
    } else {
      context.push(AppRoutes.checkoutPayment);
    }
  }

  Future<void> _openVoucher(CheckoutSession s) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _VoucherSheet(current: s.voucherCode),
    );
    if (result == null) return; // sheet ditutup tanpa memilih
    checkout.setVoucher(result.isEmpty ? null : result);
  }

  Widget _addressCard(CheckoutSession s) {
    final a = s.address;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(AppIcons.pin, size: 24, color: AppColors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${a.recipient} · ${a.label}',
                      style: AppTextStyles.title.copyWith(fontSize: 15),
                    ),
                    Text(a.phone, style: AppTextStyles.caption),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => context.push(AppRoutes.addresses, extra: true),
                child: Row(
                  children: [
                    Text(
                      'Ubah',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Icon(
                      AppIcons.chevronRight,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            a.fullAddress,
            style: AppTextStyles.caption.copyWith(fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _storeCard(CheckoutSession s) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.store.name, style: AppTextStyles.title.copyWith(fontSize: 15)),
          const SizedBox(height: 12),
          for (final line in s.lines) ...[
            OrderLineTile(line: line),
            const SizedBox(height: 12),
          ],
          AppTextField(
            label: 'Catatan untuk penjual',
            hint: 'Tolong bungkus untuk hadiah, ya.',
            prefixIcon: AppIcons.edit,
            controller: _note,
          ),
        ],
      ),
    );
  }

  Widget _voucherRow(CheckoutSession s) {
    final applied = s.voucherCode != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openVoucher(s),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            const Icon(AppIcons.voucher, size: 26, color: AppColors.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Voucher',
                    style: AppTextStyles.title.copyWith(fontSize: 15),
                  ),
                  Text(
                    applied
                        ? '${s.voucherCode} · hemat ${formatRupiah(s.discount)}'
                        : 'Gunakan kode atau pilih voucher',
                    style: AppTextStyles.caption.copyWith(
                      color: applied
                          ? AppColors.success
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              AppIcons.chevronRight,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: checkout,
      builder: (context, child) {
        final s = checkout.session;
        if (s == null) return const NoCheckoutSession();

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                const ScreenHeader(
                  title: 'Checkout',
                  fallbackRoute: AppRoutes.cart,
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(24, 4, 24, 12),
                  child: CheckoutStepper(current: 0),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _addressCard(s),
                        const SizedBox(height: 20),
                        Text(
                          'Cara menerima pesanan',
                          style: AppTextStyles.title,
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final d
                                in CheckoutController.offeredDeliveries(
                                  s.store,
                                ))
                              AppChip(
                                label: d.label,
                                selected: s.delivery == d,
                                onTap: () => checkout.setDelivery(d),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        InfoBox(_deliveryInfo(s)),
                        const SizedBox(height: 16),
                        _storeCard(s),
                        const SizedBox(height: 12),
                        _voucherRow(s),
                        const SizedBox(height: 16),
                        OrderSummary(session: s),
                      ],
                    ),
                  ),
                ),
                BottomActionBar(
                  child: PrimaryButton(
                    label: s.delivery == DeliveryMethod.cod
                        ? 'Lanjut ke Konfirmasi'
                        : 'Pilih Metode Pembayaran',
                    onPressed: () => _next(s),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Panel voucher. Mengembalikan kode (terpakai), '' (dilepas), atau null (ditutup).
class _VoucherSheet extends StatefulWidget {
  const _VoucherSheet({this.current});

  final String? current;

  @override
  State<_VoucherSheet> createState() => _VoucherSheetState();
}

class _VoucherSheetState extends State<_VoucherSheet> {
  late final _ctrl = TextEditingController(text: widget.current ?? '');
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _apply() {
    if (Voucher.isValid(_ctrl.text)) {
      Navigator.pop(context, Voucher.code);
    } else {
      setState(() => _error = 'Kode voucher tidak valid');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        12,
        24,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Voucher', style: AppTextStyles.h2),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Kode voucher',
            hint: 'Contoh: LOKAL10',
            prefixIcon: AppIcons.voucher,
            controller: _ctrl,
            errorText: _error,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => setState(() {
              _ctrl.text = Voucher.code;
              _error = null;
            }),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(
                    AppIcons.voucher,
                    size: 22,
                    color: AppColors.primaryDark,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          Voucher.code,
                          style: AppTextStyles.title.copyWith(fontSize: 15),
                        ),
                        Text(
                          'Diskon 10%, maks. Rp10.000',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Pakai',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          PrimaryButton(label: 'Pakai Voucher', onPressed: _apply),
          if (widget.current != null)
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context, ''),
                child: Text(
                  'Lepas voucher',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
