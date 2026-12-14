import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/photo_picker.dart';
import '../../core/utils/ui.dart';
import '../../core/utils/validators.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/bottom_action_bar.dart';
import '../../shared/widgets/info_box.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/profile_avatar.dart';
import '../../shared/widgets/screen_header.dart';
import 'profile_controller.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _name = TextEditingController(text: profileController.name);
  final _email = TextEditingController(text: profileController.email);
  final _phone = TextEditingController(text: profileController.phone);
  final Map<String, String?> _err = {};
  bool _loading = false;
  String? _photo = profileController.photoPath;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _clear(String key) {
    if (_err[key] != null) setState(() => _err[key] = null);
  }

  Future<void> _pickPhoto() async {
    final path = await pickPhoto(context);
    if (path != null && mounted) setState(() => _photo = path);
  }

  Future<void> _save() async {
    setState(() {
      _err['name'] = Validators.name(_name.text);
      _err['email'] = Validators.email(_email.text);
      _err['phone'] = Validators.phone(_phone.text);
    });
    if (_err.values.any((e) => e != null)) return;

    final emailChanged = _email.text.trim() != profileController.email;
    final phoneChanged = _phone.text.trim() != profileController.phone;

    // Ganti email atau nomor WhatsApp harus diverifikasi ulang.
    if (emailChanged || phoneChanged) {
      final target = phoneChanged
          ? 'WhatsApp ${maskPhone(_phone.text)}'
          : 'email ${_email.text.trim()}';
      final ok = await showDialog<bool>(
        context: context,
        builder: (_) => _VerifyDialog(target: target),
      );
      if (ok != true || !mounted) return;
    }

    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 600)); // simulasi
    if (!mounted) return;
    profileController.update(
      name: _name.text.trim(),
      email: _email.text.trim(),
      phone: _phone.text.trim(),
      photoPath: _photo,
    );
    showMessage(context, 'Profil diperbarui');
    context.pop();
  }

  Future<void> _changePassword() async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _PasswordSheet(),
    );
    if (ok == true && mounted) showMessage(context, 'Password diperbarui');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(
              title: 'Edit Profil',
              fallbackRoute: AppRoutes.profile,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: _pickPhoto,
                            child: ProfileAvatar(size: 96, path: _photo),
                          ),
                          TextButton(
                            onPressed: _pickPhoto,
                            child: Text(
                              'Ubah foto profil',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Nama lengkap',
                      prefixIcon: AppIcons.user,
                      controller: _name,
                      errorText: _err['name'],
                      onChanged: (_) => _clear('name'),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Email',
                      prefixIcon: AppIcons.mail,
                      controller: _email,
                      errorText: _err['email'],
                      keyboardType: TextInputType.emailAddress,
                      onChanged: (_) => _clear('email'),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Nomor WhatsApp',
                      prefixIcon: AppIcons.phone,
                      controller: _phone,
                      errorText: _err['phone'],
                      keyboardType: TextInputType.phone,
                      onChanged: (_) => _clear('phone'),
                    ),
                    const SizedBox(height: 16),
                    Text('Password', style: AppTextStyles.label),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _changePassword,
                      child: Container(
                        height: 56,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              AppIcons.lock,
                              size: 22,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '••••••••••',
                                style: AppTextStyles.body.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            Text(
                              'Ubah',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const InfoBox(
                      'Perubahan email atau nomor WhatsApp memerlukan verifikasi ulang untuk menjaga keamanan akunmu.',
                      icon: AppIcons.shield,
                    ),
                  ],
                ),
              ),
            ),
            BottomActionBar(
              child: PrimaryButton(
                label: 'Simpan Perubahan',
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

/// Dialog verifikasi ulang (simulasi: kode 6 digit apa pun diterima).
class _VerifyDialog extends StatefulWidget {
  const _VerifyDialog({required this.target});

  final String target;

  @override
  State<_VerifyDialog> createState() => _VerifyDialogState();
}

class _VerifyDialogState extends State<_VerifyDialog> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Verifikasi ulang'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Masukkan 6 digit kode yang kami kirim ke ${widget.target}.'),
          const SizedBox(height: 4),
          Text(
            '(Simulasi: kode apa saja diterima)',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _code,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            decoration: InputDecoration(
              hintText: '6 digit kode',
              errorText: _error,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () {
            if (_code.text.length == 6) {
              Navigator.pop(context, true);
            } else {
              setState(() => _error = 'Masukkan 6 digit');
            }
          },
          child: const Text('Verifikasi'),
        ),
      ],
    );
  }
}

/// Panel ganti password (simulasi, belum mengecek password lama).
class _PasswordSheet extends StatefulWidget {
  const _PasswordSheet();

  @override
  State<_PasswordSheet> createState() => _PasswordSheetState();
}

class _PasswordSheetState extends State<_PasswordSheet> {
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  String? _newErr;
  String? _confirmErr;

  @override
  void dispose() {
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    final a = Validators.password(_new.text);
    final b = Validators.confirmPassword(_confirm.text, _new.text);
    setState(() {
      _newErr = a;
      _confirmErr = b;
    });
    if (a == null && b == null) Navigator.pop(context, true);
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
            Text('Ubah password', style: AppTextStyles.h2),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Password baru',
              hint: 'Minimal 8 karakter',
              prefixIcon: AppIcons.lock,
              controller: _new,
              errorText: _newErr,
              obscure: true,
              onChanged: (_) {
                if (_newErr != null) setState(() => _newErr = null);
              },
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Konfirmasi password baru',
              hint: 'Ulangi password',
              prefixIcon: AppIcons.lock,
              controller: _confirm,
              errorText: _confirmErr,
              obscure: true,
              onChanged: (_) {
                if (_confirmErr != null) setState(() => _confirmErr = null);
              },
            ),
            const SizedBox(height: 20),
            PrimaryButton(label: 'Simpan Password', onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
