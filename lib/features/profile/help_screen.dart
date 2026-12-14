import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/ui.dart';
import '../../shared/widgets/app_chip.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/screen_header.dart';
import '../../shared/widgets/search_field.dart';

class _Faq {
  const _Faq(this.category, this.question, this.answer);

  final String category;
  final String question;
  final String answer;
}

const _faqs = [
  _Faq(
    'Belanja',
    'Bagaimana cara ambil pesanan di toko?',
    'Pilih Ambil di Tempat saat checkout. Tunggu status Siap Diambil, lalu datang sesuai jam toko dan tunjukkan nomor pesananmu.',
  ),
  _Faq(
    'Belanja',
    'Bisakah saya mengubah atau membatalkan pesanan?',
    'Pesanan yang masih berstatus Belum Bayar bisa dibatalkan dari halaman Detail Pesanan. Untuk pesanan yang sudah diproses, hubungi penjual lewat Chat Penjual.',
  ),
  _Faq(
    'Pembayaran',
    'Pembayaran sudah berhasil, status belum berubah?',
    'Pembayaran QRIS biasanya terverifikasi dalam hitungan menit. Untuk transfer bank atau e-wallet, penjual perlu memeriksa bukti pembayaranmu dulu. Kalau lebih dari 1 jam belum berubah, hubungi admin dan sertakan nomor pesanan.',
  ),
  _Faq(
    'Pembayaran',
    'Metode pembayaran apa saja yang tersedia?',
    'QRIS, transfer bank (BCA, BRI, Mandiri, BNI), e-wallet (GoPay, OVO, DANA, ShopeePay), COD, dan bayar saat ambil di tempat. Pilihan yang muncul bergantung pada cara menerima pesanan.',
  ),
  _Faq(
    'Jualan',
    'Bagaimana cara membuka toko?',
    'Buka tab Profil, ketuk "Punya karya? Buka toko, yuk!", lengkapi informasi toko, lalu pilih layanan pengiriman dan pembayaran. Akun yang sama dipakai untuk belanja dan berjualan.',
  ),
  _Faq(
    'Jualan',
    'Kapan saldo penjualan bisa ditarik?',
    'Dana tersedia setelah pembeli menyelesaikan pesanan. Penarikan diproses dalam 1–2 hari kerja.',
  ),
  _Faq(
    'Akun',
    'Bagaimana cara mengganti password?',
    'Buka Profil, Edit Profil, lalu ketuk Ubah di kolom password. Kalau lupa password, pakai "Lupa password?" di layar masuk.',
  ),
  _Faq(
    'Akun',
    'Bagaimana cara mengubah nomor WhatsApp?',
    'Ubah di Edit Profil. Perubahan email atau nomor WhatsApp memerlukan verifikasi ulang untuk menjaga keamanan akunmu.',
  ),
];

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  static const _categories = ['Belanja', 'Pembayaran', 'Jualan', 'Akun'];
  static const _email = 'bantuan@etalaseku.id';

  final _search = TextEditingController();
  String _category = 'Belanja';
  String? _openQuestion = _faqs.first.question;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _contactAdmin() async {
    await Clipboard.setData(const ClipboardData(text: _email));
    if (!mounted) return;
    showMessage(context, 'Email admin disalin: $_email');
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.trim().toLowerCase();
    final list = _faqs.where((f) {
      if (q.isEmpty) return f.category == _category;
      return f.question.toLowerCase().contains(q) ||
          f.answer.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(
              title: 'Pusat Bantuan',
              fallbackRoute: AppRoutes.profile,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: [
                  Text(
                    'Ada yang bisa dibantu?',
                    style: AppTextStyles.h1.copyWith(fontSize: 26),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Temukan jawaban atau ngobrol dengan tim kami.',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SearchField(
                    controller: _search,
                    hint: 'Ketik pertanyaanmu...',
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 14),
                  if (q.isEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final c in _categories)
                          AppChip(
                            label: c,
                            selected: _category == c,
                            onTap: () => setState(() {
                              _category = c;
                              _openQuestion = null;
                            }),
                          ),
                      ],
                    ),
                  const SizedBox(height: 20),
                  Text(
                    'Pertanyaan yang sering ditanya',
                    style: AppTextStyles.h3,
                  ),
                  const SizedBox(height: 12),
                  if (list.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        'Tidak ada hasil untuk “${_search.text.trim()}”. Coba kata kunci lain atau hubungi admin.',
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  else
                    for (final f in list)
                      _FaqTile(
                        faq: f,
                        open: _openQuestion == f.question,
                        onTap: () => setState(() {
                          _openQuestion = _openQuestion == f.question
                              ? null
                              : f.question;
                        }),
                      ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.primaryTint),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Masih butuh bantuan?', style: AppTextStyles.h3),
                        const SizedBox(height: 6),
                        Text(
                          'Admin siap membantu Senin–Sabtu, pukul 09.00–17.00 WIB.',
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        PrimaryButton(
                          label: 'Hubungi Admin',
                          icon: AppIcons.headset,
                          onPressed: _contactAdmin,
                        ),
                        const SizedBox(height: 10),
                        Center(
                          child: Text(_email, style: AppTextStyles.caption),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.faq, required this.open, required this.onTap});

  final _Faq faq;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        alignment: Alignment.topCenter,
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      faq.question,
                      style: AppTextStyles.title.copyWith(fontSize: 15),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    open ? AppIcons.chevronUp : AppIcons.chevronDown,
                    size: 22,
                    color: AppColors.textPrimary,
                  ),
                ],
              ),
              if (open) ...[
                const SizedBox(height: 8),
                Text(
                  faq.answer,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
