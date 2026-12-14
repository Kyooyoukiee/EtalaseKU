import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_icons.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/dummy/dummy_products.dart';
import '../../shared/widgets/app_chip.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/bottom_nav_bar.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/product_card.dart';
import '../../shared/widgets/status_badge.dart';

class WidgetsDemoScreen extends StatefulWidget {
  const WidgetsDemoScreen({super.key});

  @override
  State<WidgetsDemoScreen> createState() => _WidgetsDemoScreenState();
}

class _WidgetsDemoScreenState extends State<WidgetsDemoScreen> {
  int _nav = 0;
  int _chip = 0;
  static const _chips = ['Semua', 'Karya', 'Makanan', 'Minuman'];

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(top: 28, bottom: 12),
        child: Text(text, style: AppTextStyles.h3),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Text('Tahap 2: widget bersama', style: AppTextStyles.h2),

            _title('Tombol'),
            PrimaryButton(label: 'Lanjut', icon: AppIcons.chevronRight, onPressed: () {}),
            const SizedBox(height: 12),
            PrimaryButton(label: 'Tambah ke Keranjang', outlined: true, onPressed: () {}),
            const SizedBox(height: 12),
            const PrimaryButton(label: 'Nonaktif', onPressed: null),
            const SizedBox(height: 12),
            PrimaryButton(label: 'Memuat', isLoading: true, onPressed: () {}),

            _title('Kolom input'),
            const AppTextField(
              label: 'Email/No. WhatsApp',
              hint: 'Masukkan email atau nomor WhatsApp',
              prefixIcon: AppIcons.mail,
            ),
            const SizedBox(height: 16),
            const AppTextField(
              label: 'Password',
              hint: 'Masukkan password',
              prefixIcon: AppIcons.lock,
              obscure: true,
            ),
            const SizedBox(height: 16),
            const AppTextField(
              label: 'Email',
              hint: 'nadia@email',
              prefixIcon: AppIcons.mail,
              errorText: 'Email tidak valid',
            ),

            _title('Chip dan badge'),
            Wrap(
              spacing: 8,
              children: [
                for (var i = 0; i < _chips.length; i++)
                  AppChip(
                    label: _chips[i],
                    selected: _chip == i,
                    onTap: () => setState(() => _chip = i),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            const Wrap(
              spacing: 8,
              children: [
                StatusBadge('Siap diambil', tone: BadgeTone.green),
                StatusBadge('Dikirim'),
                StatusBadge('Nonaktif', tone: BadgeTone.red),
              ],
            ),

            _title('Kartu produk'),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: ProductCard(product: dummyProducts[0])),
                const SizedBox(width: 16),
                Expanded(child: ProductCard(product: dummyProducts[1])),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: ProductCard(product: dummyProducts[2])),
                const SizedBox(width: 16),
                Expanded(child: ProductCard(product: dummyProducts[3])),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _nav,
        onTap: (i) => setState(() => _nav = i),
        items: const [
          NavItem(icon: AppIcons.home, activeIcon: AppIcons.homeActive, label: 'Beranda'),
          NavItem(icon: AppIcons.explore, activeIcon: AppIcons.exploreActive, label: 'Jelajah'),
          NavItem(icon: AppIcons.chat, activeIcon: AppIcons.chatActive, label: 'Pesan', hasDot: true),
          NavItem(icon: AppIcons.orders, activeIcon: AppIcons.ordersActive, label: 'Pesanan', hasDot: true),
          NavItem(icon: AppIcons.profile, activeIcon: AppIcons.profileActive, label: 'Profil'),
        ],
      ),
    );
  }
}