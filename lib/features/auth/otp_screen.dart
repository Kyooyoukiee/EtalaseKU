import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../shared/widgets/info_box.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/screen_header.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.phone});

  final String phone;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const _length = 6;
  static const _resendSeconds = 60;

  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _seconds = _resendSeconds;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _seconds = _resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _seconds--);
      if (_seconds <= 0) t.cancel();
    });
  }

  String get _countdown {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _resend() {
    _controller.clear();
    setState(_startTimer);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Kode baru sudah dikirim')),
    );
  }

  Future<void> _verify() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1)); // simulasi, kode apa pun diterima
    if (!mounted) return;
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final code = _controller.text;
    final complete = code.length == _length;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'Verifikasi akun', fallbackRoute: AppRoutes.login),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: SvgPicture.asset(
                        'assets/illustrations/payment_card.svg',
                        height: 170,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Cek WhatsApp kamu', style: AppTextStyles.h1.copyWith(fontSize: 26)),
                    const SizedBox(height: 8),
                    Text(
                      'Masukkan 6 digit kode yang kami kirim ke WhatsApp ${maskPhone(widget.phone)}.',
                      style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 24),
                    // Kolom input asli disembunyikan; kotak-kotak di bawah hanya tampilan.
                    Opacity(
                      opacity: 0,
                      child: SizedBox(
                        width: 1,
                        height: 1,
                        child: TextField(
                          controller: _controller,
                          focusNode: _focus,
                          autofocus: true,
                          keyboardType: TextInputType.number,
                          enableInteractiveSelection: false,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(_length),
                          ],
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _focus.requestFocus,
                      child: Row(
                        children: [
                          for (var i = 0; i < _length; i++) ...[
                            if (i > 0) const SizedBox(width: 10),
                            Expanded(
                              child: _OtpBox(
                                char: i < code.length ? code[i] : null,
                                active: _focus.hasFocus &&
                                    i == (code.length >= _length ? _length - 1 : code.length),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: _seconds > 0
                          ? Text.rich(
                              TextSpan(
                                style: AppTextStyles.caption.copyWith(fontSize: 13),
                                children: [
                                  const TextSpan(text: 'Kirim ulang kode dalam '),
                                  TextSpan(
                                    text: _countdown,
                                    style: const TextStyle(
                                      color: AppColors.primaryDark,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : TextButton(
                              onPressed: _resend,
                              child: Text(
                                'Kirim ulang kode',
                                style: AppTextStyles.bodyMedium
                                    .copyWith(color: AppColors.primaryDark),
                              ),
                            ),
                    ),
                    const SizedBox(height: 20),
                    const InfoBox(
                      'Jangan bagikan kode ini kepada siapa pun, termasuk pihak EtalaseKU.',
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: TextButton(
                        onPressed: () => context.pop(),
                        child: Text(
                          'Ubah nomor WhatsApp',
                          style: AppTextStyles.bodyMedium
                              .copyWith(color: AppColors.primaryDark),
                        ),
                      ),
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
                label: 'Verifikasi',
                isLoading: _loading,
                onPressed: complete ? _verify : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OtpBox extends StatelessWidget {
  const _OtpBox({required this.char, required this.active});

  final String? char;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      height: 64,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: active ? AppColors.primary : AppColors.border,
          width: active ? 1.5 : 1,
        ),
      ),
      child: Center(
        child: Text(
          char ?? '–',
          style: AppTextStyles.h2.copyWith(
            color: char == null ? AppColors.textHint : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}