import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/screen_header.dart';

class _InfoPage {
  const _InfoPage(this.title, this.sections);

  final String title;
  final List<(String, String)> sections;
}

const _pages = <String, _InfoPage>{
  'terms': _InfoPage('Syarat & Ketentuan', [
    (
      'Penggunaan layanan',
      'EtalaseKU mempertemukan pembeli dengan penjual karya dan usaha lokal. Dengan memakai aplikasi, kamu setuju menggunakannya secara jujur dan sesuai hukum yang berlaku.',
    ),
    (
      'Akun',
      'Satu akun bisa dipakai untuk belanja dan berjualan. Jaga kerahasiaan password dan kode verifikasi, dan jangan membagikannya kepada siapa pun.',
    ),
    (
      'Pesanan dan pembayaran',
      'Pembayaran dilakukan hanya melalui informasi pembayaran resmi di aplikasi. Penjual menyiapkan pesanan setelah pembayaran terverifikasi, atau sesuai metode yang kamu pilih.',
    ),
    (
      'Produk dan penjual',
      'Penjual bertanggung jawab atas keaslian, kualitas, dan deskripsi produk yang mereka unggah.',
    ),
    (
      'Perubahan ketentuan',
      'Ketentuan ini dapat diperbarui sewaktu-waktu. Perubahan penting akan diberitahukan lewat aplikasi.',
    ),
  ]),
  'privacy': _InfoPage('Privasi & keamanan', [
    (
      'Data yang kami kumpulkan',
      'Nama, email, nomor WhatsApp, alamat, dan riwayat pesananmu, untuk memproses pesanan dan menjaga keamanan akun.',
    ),
    (
      'Berbagi data',
      'Alamat dan nomor WhatsApp hanya dibagikan kepada penjual dan kurir yang mengurus pesananmu.',
    ),
    (
      'Keamanan',
      'Jangan bagikan kode verifikasi kepada siapa pun, termasuk pihak EtalaseKU. Pembayaran hanya melalui informasi pembayaran resmi di aplikasi.',
    ),
    (
      'Hakmu',
      'Kamu bisa mengubah datamu di Edit Profil dan meminta penutupan akun lewat Pengaturan.',
    ),
  ]),
  'about': _InfoPage('Tentang EtalaseKU', [
    (
      'EtalaseKU',
      'Etalase untuk karya dan usaha lokal Indonesia. Karya lokal, cerita yang dekat.',
    ),
    ('Versi', '1.0.0'),
    ('Kontak', 'bantuan@etalaseku.id'),
  ]),
};

class InfoPageScreen extends StatelessWidget {
  const InfoPageScreen({super.key, required this.kind});

  final String kind;

  @override
  Widget build(BuildContext context) {
    final page = _pages[kind] ?? _pages['about']!;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: page.title, fallbackRoute: AppRoutes.settings),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
                children: [
                  for (final (heading, body) in page.sections) ...[
                    Text(heading, style: AppTextStyles.h3),
                    const SizedBox(height: 6),
                    Text(
                      body,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
