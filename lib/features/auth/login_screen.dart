import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/validators.dart';
import '../../shared/widgets/app_logo.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/primary_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _id = TextEditingController();
  final _pass = TextEditingController();
  String? _idError;
  String? _passError;
  bool _loading = false;

  @override
  void dispose() {
    _id.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final idErr = Validators.emailOrPhone(_id.text);
    final passErr = Validators.password(_pass.text);
    setState(() {
      _idError = idErr;
      _passError = passErr;
    });
    if (idErr != null || passErr != null) return;

    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1)); // simulasi, belum ada server
    if (!mounted) return;
    context.go(AppRoutes.home);
  }

  void _googleSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Masuk dengan Google belum tersedia di prototype')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppLogo(size: 24),
              const SizedBox(height: 8),
              Center(
                child: SvgPicture.asset('assets/illustrations/store.svg', height: 150),
              ),
              const SizedBox(height: 8),
              Text('Selamat datang lagi 👋',
                  style: AppTextStyles.h1.copyWith(fontSize: 26)),
              const SizedBox(height: 6),
              Text(
                'Masuk dan temukan hal baik di sekitarmu.',
                style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              AppTextField(
                label: 'Email/No. WhatsApp',
                hint: 'Masukkan email atau nomor WhatsApp',
                prefixIcon: AppIcons.mail,
                controller: _id,
                errorText: _idError,
                keyboardType: TextInputType.emailAddress,
                onChanged: (_) {
                  if (_idError != null) setState(() => _idError = null);
                },
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Password',
                hint: 'Masukkan password',
                prefixIcon: AppIcons.lock,
                controller: _pass,
                errorText: _passError,
                obscure: true,
                onChanged: (_) {
                  if (_passError != null) setState(() => _passError = null);
                },
              ),
              Center(
                child: TextButton(
                  onPressed: () => context.push(AppRoutes.forgotPassword),
                  child: Text(
                    'Lupa password?',
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primaryDark),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              PrimaryButton(label: 'Masuk', isLoading: _loading, onPressed: _submit),
              const SizedBox(height: 16),
              Center(child: Text('atau', style: AppTextStyles.caption)),
              const SizedBox(height: 16),
              _GoogleButton(onTap: _googleSoon),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Belum punya akun? ', style: AppTextStyles.body),
                  GestureDetector(
                    onTap: () => context.push(AppRoutes.register),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'Daftar',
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
    );
  }
}

class _GoogleButton extends StatelessWidget {
  const _GoogleButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset('assets/images/google_g.svg', width: 22, height: 22),
            const SizedBox(width: 12),
            Text('Masuk dengan Google', style: AppTextStyles.title.copyWith(fontSize: 15)),
          ],
        ),
      ),
    );
  }
}