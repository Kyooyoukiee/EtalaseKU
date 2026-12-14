import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../shared/widgets/app_chip.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/bottom_action_bar.dart';
import '../../shared/widgets/info_box.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/screen_header.dart';
import '../checkout/payment_options.dart';
import '../profile/profile_controller.dart';
import 'wallet_controller.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  late final _amount = TextEditingController(
    text: walletController.balance >= WalletController.minWithdraw
        ? (walletController.balance < 500000
                  ? walletController.balance
                  : 500000)
              .toString()
        : '',
  );
  bool _loading = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  int get _value => int.tryParse(_amount.text) ?? 0;

  String? get _error {
    if (_amount.text.isEmpty) return null;
    if (_value < WalletController.minWithdraw) {
      return 'Minimum penarikan ${formatRupiah(WalletController.minWithdraw)}';
    }
    if (_value > walletController.balance) return 'Melebihi saldo tersedia';
    return null;
  }

  bool get _valid => _amount.text.isNotEmpty && _error == null;

  Future<void> _changeAccount() async {
    final result = await showModalBottomSheet<BankAccount>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BankSheet(current: walletController.account),
    );
    if (result != null) walletController.setAccount(result);
  }

  Future<void> _submit() async {
    final amount = _value;
    final account = walletController.account;

    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tarik saldo?'),
        content: Text(
          '${formatRupiah(amount)} akan dikirim ke ${account.bank} · ${account.number} a.n. ${profileController.name}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Tarik'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;

    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 800)); // simulasi
    if (!mounted) return;

    walletController.withdraw(amount);
    final messenger = ScaffoldMessenger.of(context);
    context.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Penarikan ${formatRupiah(amount)} diproses dalam 1–2 hari kerja',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: walletController,
          builder: (context, child) {
            final wallet = walletController;
            final account = wallet.account;
            final quick = <int>{
              if (wallet.balance >= 100000) 100000,
              if (wallet.balance >= 500000) 500000,
              if (wallet.balance >= WalletController.minWithdraw)
                wallet.balance,
            }.toList();

            return Column(
              children: [
                const ScreenHeader(
                  title: 'Tarik Saldo',
                  eyebrow: 'MODE PENJUAL',
                  fallbackRoute: AppRoutes.sellerWallet,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: AppColors.primaryTint),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Saldo tersedia',
                                style: AppTextStyles.body.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                formatRupiah(wallet.balance),
                                style: AppTextStyles.price.copyWith(
                                  fontSize: 34,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text('Rekening tujuan', style: AppTextStyles.title),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                AppIcons.bank,
                                size: 26,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${account.bank} · ${account.number}',
                                      style: AppTextStyles.title.copyWith(
                                        fontSize: 15,
                                      ),
                                    ),
                                    Text(
                                      'a.n. ${profileController.name}',
                                      style: AppTextStyles.caption,
                                    ),
                                  ],
                                ),
                              ),
                              GestureDetector(
                                onTap: _changeAccount,
                                child: Text(
                                  'Ubah',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        AppTextField(
                          label: 'Nominal penarikan',
                          hint: '500000',
                          prefixIcon: AppIcons.cash,
                          controller: _amount,
                          errorText: _error,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(9),
                          ],
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Minimum ${formatRupiah(WalletController.minWithdraw)} · Maksimum ${formatRupiah(wallet.balance)}',
                          style: AppTextStyles.caption.copyWith(fontSize: 13),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final q in quick)
                              AppChip(
                                label: q == wallet.balance
                                    ? 'Semua saldo'
                                    : formatRupiah(q),
                                selected: _value == q,
                                onTap: () =>
                                    setState(() => _amount.text = q.toString()),
                              ),
                          ],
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
                            children: [
                              _row(
                                'Nominal',
                                _valid ? formatRupiah(_value) : '-',
                              ),
                              _row(
                                'Biaya penarikan',
                                'Gratis',
                                color: AppColors.success,
                              ),
                              const Divider(height: 24),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Diterima di rekening',
                                      style: AppTextStyles.title.copyWith(
                                        color: AppColors.primaryDark,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    _valid ? formatRupiah(_value) : '-',
                                    style: AppTextStyles.price.copyWith(
                                      fontSize: 18,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        const InfoBox(
                          'Penarikan diproses dalam 1–2 hari kerja. Pastikan nama pemilik rekening sesuai dengan akunmu.',
                          icon: AppIcons.shield,
                        ),
                      ],
                    ),
                  ),
                ),
                BottomActionBar(
                  child: PrimaryButton(
                    label: _valid
                        ? 'Tarik ${formatRupiah(_value)}'
                        : 'Tarik Saldo',
                    isLoading: _loading,
                    onPressed: _valid ? _submit : null,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _row(String label, String value, {Color? color}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
        ),
        Text(value, style: AppTextStyles.bodyMedium.copyWith(color: color)),
      ],
    ),
  );
}

/// Panel ganti rekening tujuan.
class _BankSheet extends StatefulWidget {
  const _BankSheet({required this.current});

  final BankAccount current;

  @override
  State<_BankSheet> createState() => _BankSheetState();
}

class _BankSheetState extends State<_BankSheet> {
  late String _bank = widget.current.bank;
  late final _number = TextEditingController(text: widget.current.number);
  String? _error;

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  void _submit() {
    final digits = _number.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 8 || digits.length > 16) {
      setState(() => _error = 'Nomor rekening 8–16 digit');
      return;
    }
    Navigator.pop(context, BankAccount(_bank, groupDigits(digits)));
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
            Text('Rekening tujuan', style: AppTextStyles.h2),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final b in banks)
                  AppChip(
                    label: b.name,
                    selected: _bank == b.name,
                    onTap: () => setState(() => _bank = b.name),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Nomor rekening',
              hint: '1234 5678 90',
              prefixIcon: AppIcons.bank,
              controller: _number,
              errorText: _error,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
                LengthLimitingTextInputFormatter(24),
              ],
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
            ),
            const SizedBox(height: 12),
            InfoBox(
              'Nama pemilik rekening harus sesuai dengan akunmu (${profileController.name}).',
            ),
            const SizedBox(height: 20),
            PrimaryButton(label: 'Simpan Rekening', onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
