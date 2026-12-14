import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/validators.dart';
import '../../shared/widgets/app_checkbox.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/screen_header.dart';
import '../profile/profile_controller.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();

  final Map<String, String?> _err = {};
  bool _agree = false;
  bool _agreeError = false;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _clear(String key) {
    if (_err[key] != null) setState(() => _err[key] = null);
  }

  Future<void> _submit() async {
    setState(() {
      _err['name'] = Validators.name(_name.text);
      _err['email'] = Validators.email(_email.text);
      _err['phone'] = Validators.phone(_phone.text);
      _err['pass'] = Validators.password(_pass.text);
      _err['confirm'] = Validators.confirmPassword(_confirm.text, _pass.text);
      _agreeError = !_agree;
    });
    if (_err.values.any((e) => e != null) || !_agree) return;

    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 800)); // simulasi
    if (!mounted) return;
    setState(() => _loading = false);
    profileController.update(
      name: _name.text.trim(),
      email: _email.text.trim(),
      phone: _phone.text.trim(),
    );
    context.push(AppRoutes.otp, extra: _phone.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(
              title: 'Buat akun',
              fallbackRoute: AppRoutes.login,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Mulai cerita lokalmu.',
                                style: AppTextStyles.h1.copyWith(fontSize: 26),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Satu akun, bisa belanja dan berjualan.',
                                style: AppTextStyles.body.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SvgPicture.asset(
                          'assets/illustrations/store.svg',
                          width: 104,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    AppTextField(
                      label: 'Nama Lengkap',
                      hint: 'Nadia Putri',
                      prefixIcon: AppIcons.user,
                      controller: _name,
                      errorText: _err['name'],
                      onChanged: (_) => _clear('name'),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Email',
                      hint: 'nadia.putri@email.com',
                      prefixIcon: AppIcons.mail,
                      controller: _email,
                      errorText: _err['email'],
                      keyboardType: TextInputType.emailAddress,
                      onChanged: (_) => _clear('email'),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Nomor WhatsApp',
                      hint: '0812 3456 7890',
                      prefixIcon: AppIcons.phone,
                      controller: _phone,
                      errorText: _err['phone'],
                      keyboardType: TextInputType.phone,
                      onChanged: (_) => _clear('phone'),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Password',
                      hint: 'Minimal 8 karakter',
                      prefixIcon: AppIcons.lock,
                      controller: _pass,
                      errorText: _err['pass'],
                      obscure: true,
                      onChanged: (_) => _clear('pass'),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Konfirmasi Password',
                      hint: 'Ulangi password',
                      prefixIcon: AppIcons.lock,
                      controller: _confirm,
                      errorText: _err['confirm'],
                      obscure: true,
                      onChanged: (_) => _clear('confirm'),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        AppCheckbox(
                          value: _agree,
                          onChanged: (v) => setState(() {
                            _agree = v;
                            _agreeError = false;
                          }),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              style: AppTextStyles.body,
                              children: [
                                const TextSpan(text: 'Saya menyetujui '),
                                TextSpan(
                                  text: 'Syarat & Ketentuan',
                                  style: AppTextStyles.body.copyWith(
                                    color: AppColors.primaryDark,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const TextSpan(text: '.'),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_agreeError)
                      Padding(
                        padding: const EdgeInsets.only(top: 8, left: 36),
                        child: Text(
                          'Centang dulu Syarat & Ketentuan ya',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Sudah punya akun? ', style: AppTextStyles.body),
                        GestureDetector(
                          onTap: () => context.go(AppRoutes.login),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              'Masuk',
                              style: AppTextStyles.body.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: PrimaryButton(
                label: 'Daftar',
                isLoading: _loading,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
