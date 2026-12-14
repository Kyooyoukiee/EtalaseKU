import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/ui.dart';
import '../../core/utils/validators.dart';
import '../../data/models/address.dart';
import '../../shared/widgets/app_chip.dart';
import '../../shared/widgets/app_switch.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/bottom_action_bar.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/screen_header.dart';
import 'address_controller.dart';
import 'profile_controller.dart';
import 'widgets/map_placeholder.dart';

/// Form tambah alamat. Kalau [address] diisi, berarti mengubah alamat itu.
class AddressFormScreen extends StatefulWidget {
  const AddressFormScreen({super.key, this.address});

  final Address? address;

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  late final bool _isEdit = widget.address != null;
  late final _recipient = TextEditingController(
    text: widget.address?.recipient ?? profileController.name,
  );
  late final _phone = TextEditingController(
    text: widget.address?.phone ?? profileController.phone,
  );
  late final _label = TextEditingController(text: widget.address?.label ?? '');
  late final _city = TextEditingController(text: widget.address?.city ?? '');
  late final _street = TextEditingController(
    text: widget.address?.street ?? '',
  );
  late final _landmark = TextEditingController(
    text: widget.address?.landmark ?? '',
  );
  late bool _primary =
      widget.address?.isPrimary ?? addressController.items.isEmpty;

  final Map<String, String?> _err = {};
  bool _loading = false;

  /// Alamat utama yang sedang diubah tidak boleh dimatikan statusnya.
  bool get _locked => _isEdit && widget.address!.isPrimary;

  @override
  void dispose() {
    _recipient.dispose();
    _phone.dispose();
    _label.dispose();
    _city.dispose();
    _street.dispose();
    _landmark.dispose();
    super.dispose();
  }

  void _clear(String key) {
    if (_err[key] != null) setState(() => _err[key] = null);
  }

  String? _required(String v, String message) =>
      v.trim().isEmpty ? message : null;

  Future<void> _save() async {
    setState(() {
      _err['recipient'] = Validators.name(_recipient.text);
      _err['phone'] = Validators.phone(_phone.text);
      _err['label'] = _required(_label.text, 'Label alamat wajib diisi');
      _err['city'] = _required(_city.text, 'Kota dan kode pos wajib diisi');
      _err['street'] = _required(_street.text, 'Alamat lengkap wajib diisi');
    });
    if (_err.values.any((e) => e != null)) return;

    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 500)); // simulasi
    if (!mounted) return;

    addressController.save(
      Address(
        id: widget.address?.id ?? addressController.newId(),
        label: _label.text.trim(),
        recipient: _recipient.text.trim(),
        phone: _phone.text.trim(),
        street: _street.text.trim(),
        city: _city.text.trim(),
        landmark: _landmark.text.trim(),
        isPrimary: _primary,
      ),
    );
    showMessage(context, 'Alamat disimpan');
    context.pop();
  }

  Future<void> _delete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus alamat?'),
        content: const Text('Alamat yang dihapus tidak bisa dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;

    if (addressController.remove(widget.address!.id)) {
      showMessage(context, 'Alamat dihapus');
      context.pop();
    } else {
      showMessage(context, 'Minimal harus ada satu alamat tersimpan');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: _isEdit ? 'Ubah Alamat' : 'Tambah Alamat',
              fallbackRoute: AppRoutes.addresses,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MapPlaceholder(
                      onTap: () => showMessage(
                        context,
                        'Peta sungguhan dipasang nanti, kalau layanan peta sudah ada',
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'Nama penerima',
                            hint: 'Nadia Putri',
                            controller: _recipient,
                            errorText: _err['recipient'],
                            onChanged: (_) => _clear('recipient'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppTextField(
                            label: 'Nomor WhatsApp',
                            hint: '0812 3456 7890',
                            controller: _phone,
                            errorText: _err['phone'],
                            keyboardType: TextInputType.phone,
                            onChanged: (_) => _clear('phone'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Label alamat',
                      hint: 'Rumah',
                      prefixIcon: AppIcons.home,
                      controller: _label,
                      errorText: _err['label'],
                      onChanged: (_) {
                        _clear('label');
                        setState(() {});
                      },
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final l in const ['Rumah', 'Kantor', 'Lainnya'])
                          AppChip(
                            label: l,
                            selected: _label.text.trim() == l,
                            onTap: () => setState(() {
                              _label.text = l;
                              _err['label'] = null;
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Kota & kode pos',
                      hint: 'Bandung, Jawa Barat · 40135',
                      prefixIcon: AppIcons.pin,
                      controller: _city,
                      errorText: _err['city'],
                      onChanged: (_) => _clear('city'),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Alamat lengkap',
                      hint: 'Jl. Melati No. 12, RT 03/RW 02, Dago, Coblong',
                      controller: _street,
                      errorText: _err['street'],
                      maxLines: 3,
                      onChanged: (_) => _clear('street'),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Patokan (opsional)',
                      hint: 'Pagar putih, dekat taman kecil',
                      controller: _landmark,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Jadikan alamat utama',
                                style: AppTextStyles.title.copyWith(
                                  fontSize: 15,
                                ),
                              ),
                              if (_locked)
                                Text(
                                  'Ini alamat utama saat ini. Pilih alamat lain untuk menggantinya.',
                                  style: AppTextStyles.caption,
                                ),
                            ],
                          ),
                        ),
                        AppSwitch(
                          value: _primary,
                          onChanged: _locked
                              ? (_) => showMessage(
                                  context,
                                  'Jadikan alamat lain sebagai utama untuk mengganti',
                                )
                              : (v) => setState(() => _primary = v),
                        ),
                      ],
                    ),
                    if (_isEdit) ...[
                      const SizedBox(height: 12),
                      Center(
                        child: TextButton(
                          onPressed: _delete,
                          child: Text(
                            'Hapus alamat',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.error,
                            ),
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
                label: 'Simpan Alamat',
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
