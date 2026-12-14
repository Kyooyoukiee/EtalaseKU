import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/ui.dart';
import '../../shared/widgets/app_chip.dart';
import '../../shared/widgets/app_switch.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/bottom_action_bar.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/screen_header.dart';
import '../profile/address_controller.dart';
import '../profile/profile_controller.dart';
import 'seller_controller.dart';
import 'wallet_controller.dart';

class SellerSettingsScreen extends StatefulWidget {
  const SellerSettingsScreen({super.key});

  @override
  State<SellerSettingsScreen> createState() => _SellerSettingsScreenState();
}

class _SellerSettingsScreenState extends State<SellerSettingsScreen> {
  // Dikerjakan pada salinan, baru disimpan saat menekan "Simpan Pengaturan".
  late final SellerStore _d = sellerController.store!.clone();
  String? _error;
  bool _loading = false;

  TimeOfDay _parse(String t) {
    final p = t.split('.');
    return TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
  }

  String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}.${t.minute.toString().padLeft(2, '0')}';

  int _mins(TimeOfDay t) => t.hour * 60 + t.minute;

  Future<void> _editStore() async {
    final result = await showModalBottomSheet<(String, String)>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _StoreSheet(name: _d.name, description: _d.description),
    );
    if (result == null) return;
    setState(() {
      _d.name = result.$1;
      _d.description = result.$2;
    });
  }

  Future<void> _editAddress() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddressSheet(address: _d.address),
    );
    if (result != null) setState(() => _d.address = result);
  }

  Future<void> _editHours() async {
    final open = await showTimePicker(
      context: context,
      initialTime: _parse(_d.openTime),
      helpText: 'JAM BUKA',
    );
    if (open == null || !mounted) return;
    final close = await showTimePicker(
      context: context,
      initialTime: _parse(_d.closeTime),
      helpText: 'JAM TUTUP',
    );
    if (close == null || !mounted) return;
    if (_mins(close) <= _mins(open)) {
      showMessage(context, 'Jam tutup harus setelah jam buka');
      return;
    }
    setState(() {
      _d.openTime = _fmt(open);
      _d.closeTime = _fmt(close);
    });
  }

  Future<void> _save() async {
    final err = _d.validate();
    setState(() => _error = err);
    if (err != null) return;

    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 500)); // simulasi
    if (!mounted) return;
    sellerController.updateStore(_d);
    showMessage(context, 'Pengaturan toko disimpan');
    context.pop();
  }

  Widget _card(List<Widget> children) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(children: children),
  );

  Widget _tapRow({
    required IconData icon,
    required String title,
    required String subtitle,
    String? trailing,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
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
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            if (trailing != null)
              Text(
                trailing,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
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

  Widget _switchRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    VoidCallback? onTapText,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 24, color: AppColors.primary),
          const SizedBox(width: 14),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTapText,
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
          ),
          AppSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final account = walletController.account;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(
              title: 'Pengaturan Toko',
              eyebrow: 'MODE PENJUAL',
              fallbackRoute: AppRoutes.sellerProfile,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: [
                  _card([
                    _tapRow(
                      icon: AppIcons.store,
                      title: _d.name,
                      subtitle: _d.description.isEmpty
                          ? 'Tambahkan deskripsi toko'
                          : _d.description,
                      trailing: 'Edit',
                      onTap: _editStore,
                    ),
                    const Divider(height: 1),
                    _tapRow(
                      icon: AppIcons.pin,
                      title: 'Alamat toko',
                      subtitle: _d.address,
                      onTap: _editAddress,
                    ),
                  ]),
                  const SizedBox(height: 16),
                  _card([
                    _tapRow(
                      icon: AppIcons.clock,
                      title: 'Jam operasional',
                      subtitle: 'Senin–Sabtu · ${_d.openTime}–${_d.closeTime}',
                      onTap: _editHours,
                    ),
                    const Divider(height: 1),
                    _switchRow(
                      icon: AppIcons.sun,
                      title: 'Mode libur',
                      subtitle: 'Tutup toko sementara dari pesanan baru',
                      value: _d.vacationMode,
                      onChanged: (v) => setState(() => _d.vacationMode = v),
                    ),
                  ]),
                  const SizedBox(height: 24),
                  Text('Pengiriman & pengambilan', style: AppTextStyles.h3),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      AppChip(
                        label: '${_d.pickup ? '✓ ' : ''}Ambil di tempat',
                        selected: _d.pickup,
                        onTap: () => setState(() => _d.pickup = !_d.pickup),
                      ),
                      AppChip(
                        label: '${_d.courier ? '✓ ' : ''}Antar kurir',
                        selected: _d.courier,
                        onTap: () => setState(() => _d.courier = !_d.courier),
                      ),
                      AppChip(
                        label: '${_d.cod ? '✓ ' : ''}COD',
                        selected: _d.cod,
                        onTap: () => setState(() => _d.cod = !_d.cod),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text('Pembayaran toko', style: AppTextStyles.h3),
                  const SizedBox(height: 12),
                  _card([
                    _switchRow(
                      icon: AppIcons.qrCode,
                      title: 'QRIS',
                      subtitle: _d.qrisUploaded
                          ? 'Kode toko terunggah'
                          : 'Belum ada kode · ketuk untuk unggah',
                      value: _d.payQris,
                      onChanged: (v) => setState(() => _d.payQris = v),
                      onTapText: () => setState(() => _d.qrisUploaded = true),
                    ),
                    _switchRow(
                      icon: AppIcons.bank,
                      title: 'Transfer Bank',
                      subtitle:
                          '${account.bank} · a.n. ${profileController.name}',
                      value: _d.payBank,
                      onChanged: (v) => setState(() => _d.payBank = v),
                    ),
                    _switchRow(
                      icon: AppIcons.wallet,
                      title: 'E-Wallet',
                      subtitle: 'GoPay, OVO, DANA, ShopeePay',
                      value: _d.payEwallet,
                      onChanged: (v) => setState(() => _d.payEwallet = v),
                    ),
                    _switchRow(
                      icon: AppIcons.cash,
                      title: 'COD / Bayar saat ambil',
                      subtitle: 'Tunai di toko atau ke kurir',
                      value: _d.payCash,
                      onChanged: (v) => setState(() => _d.payCash = v),
                    ),
                  ]),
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
            BottomActionBar(
              child: PrimaryButton(
                label: 'Simpan Pengaturan',
                isLoading: _loading,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, required this.children});

  final String title;
  final List<Widget> children;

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
      child: SingleChildScrollView(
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
            Text(title, style: AppTextStyles.h2),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _StoreSheet extends StatefulWidget {
  const _StoreSheet({required this.name, required this.description});

  final String name;
  final String description;

  @override
  State<_StoreSheet> createState() => _StoreSheetState();
}

class _StoreSheetState extends State<_StoreSheet> {
  late final _name = TextEditingController(text: widget.name);
  late final _desc = TextEditingController(text: widget.description);
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: 'Edit toko',
      children: [
        AppTextField(
          label: 'Nama toko',
          prefixIcon: AppIcons.store,
          controller: _name,
          errorText: _error,
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
        ),
        const SizedBox(height: 16),
        AppTextField(label: 'Deskripsi toko', controller: _desc, maxLines: 3),
        const SizedBox(height: 20),
        PrimaryButton(
          label: 'Simpan',
          onPressed: () {
            if (_name.text.trim().length < 3) {
              setState(() => _error = 'Nama toko minimal 3 karakter');
              return;
            }
            Navigator.pop(context, (_name.text.trim(), _desc.text.trim()));
          },
        ),
      ],
    );
  }
}

class _AddressSheet extends StatefulWidget {
  const _AddressSheet({required this.address});

  final String address;

  @override
  State<_AddressSheet> createState() => _AddressSheetState();
}

class _AddressSheetState extends State<_AddressSheet> {
  late final _address = TextEditingController(text: widget.address);
  String? _error;

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: 'Alamat toko',
      children: [
        AppTextField(
          label: 'Alamat lengkap',
          prefixIcon: AppIcons.pin,
          controller: _address,
          errorText: _error,
          maxLines: 3,
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => setState(
              () => _address.text = addressController.primary.fullAddress,
            ),
            child: Text(
              'Pakai alamat utamaku',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        PrimaryButton(
          label: 'Simpan',
          onPressed: () {
            if (_address.text.trim().length < 8) {
              setState(() => _error = 'Alamat toko wajib diisi');
              return;
            }
            Navigator.pop(context, _address.text.trim());
          },
        ),
      ],
    );
  }
}
