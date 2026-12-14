import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/bottom_action_bar.dart';
import '../../shared/widgets/picker_field.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/screen_header.dart';
import '../../shared/widgets/step_tag.dart';
import '../../shared/widgets/upload_box.dart';
import '../profile/address_controller.dart';
import 'seller_controller.dart';

class OpenStoreScreen extends StatefulWidget {
  const OpenStoreScreen({super.key});

  @override
  State<OpenStoreScreen> createState() => _OpenStoreScreenState();
}

class _OpenStoreScreenState extends State<OpenStoreScreen> {
  late final SellerStore _s = sellerController.ensureSetup();
  late final _name = TextEditingController(text: _s.name);
  late final _desc = TextEditingController(text: _s.description);
  late final _address = TextEditingController(text: _s.address);
  late String _open = _s.openTime;
  late String _close = _s.closeTime;
  late bool _logo = _s.logoUploaded;
  final Map<String, String?> _err = {};

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    _address.dispose();
    super.dispose();
  }

  void _clear(String key) {
    if (_err[key] != null) setState(() => _err[key] = null);
  }

  int _minutes(String t) {
    final p = t.split('.');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  Future<void> _pickTime({required bool isOpen}) async {
    final parts = (isOpen ? _open : _close).split('.');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      ),
    );
    if (picked == null || !mounted) return;
    final text =
        '${picked.hour.toString().padLeft(2, '0')}.${picked.minute.toString().padLeft(2, '0')}';
    setState(() {
      if (isOpen) {
        _open = text;
      } else {
        _close = text;
      }
      _err['hours'] = null;
    });
  }

  void _next() {
    setState(() {
      _err['name'] = _name.text.trim().length < 3
          ? 'Nama toko minimal 3 karakter'
          : null;
      _err['address'] = _address.text.trim().length < 8
          ? 'Alamat toko wajib diisi'
          : null;
      _err['hours'] = _minutes(_close) <= _minutes(_open)
          ? 'Jam tutup harus setelah jam buka'
          : null;
    });
    if (_err.values.any((e) => e != null)) return;

    _s
      ..name = _name.text.trim()
      ..description = _desc.text.trim()
      ..address = _address.text.trim()
      ..openTime = _open
      ..closeTime = _close
      ..logoUploaded = _logo;
    context.push(AppRoutes.openStoreDelivery);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(
              title: 'Buka Toko',
              fallbackRoute: AppRoutes.profile,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const StepTag('1 / 2 · INFORMASI TOKO'),
                        const Spacer(),
                        const Icon(
                          AppIcons.store,
                          size: 28,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Karyamu layak dikenal.',
                      style: AppTextStyles.h1.copyWith(fontSize: 26),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Belanja dan berjualan dari akun yang sama. Lengkapi identitas toko pertamamu.',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    UploadBox(
                      label: 'Unggah foto / logo toko · JPG, PNG',
                      uploadedLabel: _logo
                          ? 'Logo terunggah · ketuk untuk mengganti'
                          : null,
                      // Simulasi: pemilih foto sungguhan dipasang nanti.
                      onTap: () => setState(() => _logo = true),
                    ),
                    const SizedBox(height: 20),
                    AppTextField(
                      label: 'Nama toko',
                      hint: 'Nadia Studio',
                      prefixIcon: AppIcons.store,
                      controller: _name,
                      errorText: _err['name'],
                      onChanged: (_) => _clear('name'),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Deskripsi toko',
                      hint: 'Karya rajut handmade untuk menemani hari-hari hangatmu.',
                      controller: _desc,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Alamat toko',
                      hint: 'Jl. Melati No. 12, Dago, Bandung 40135',
                      prefixIcon: AppIcons.pin,
                      controller: _address,
                      errorText: _err['address'],
                      maxLines: 2,
                      onChanged: (_) => _clear('address'),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () => setState(() {
                          _address.text = addressController.primary.fullAddress;
                          _err['address'] = null;
                        }),
                        child: Text(
                          'Pakai alamat utamaku',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: PickerField(
                            label: 'Buka',
                            value: _open,
                            icon: AppIcons.clock,
                            onTap: () => _pickTime(isOpen: true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PickerField(
                            label: 'Tutup',
                            value: _close,
                            icon: AppIcons.clock,
                            onTap: () => _pickTime(isOpen: false),
                          ),
                        ),
                      ],
                    ),
                    if (_err['hours'] != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6, left: 4),
                        child: Text(
                          _err['hours']!,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),
                    Text(
                      'Senin–Sabtu · Alamat ini ditampilkan untuk pengambilan di toko.',
                      style: AppTextStyles.caption.copyWith(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            BottomActionBar(
              child: PrimaryButton(
                label: 'Lanjut ke Pengiriman & Pembayaran',
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
