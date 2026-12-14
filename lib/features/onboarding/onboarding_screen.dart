import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/app_logo.dart';
import '../../shared/widgets/primary_button.dart';

class _OnboardingData {
  const _OnboardingData({
    required this.illustration,
    required this.tag,
    required this.title,
    required this.description,
  });

  final String illustration;
  final String tag;
  final String title;
  final String description;
}

const _pages = [
  _OnboardingData(
    illustration: 'assets/illustrations/store.svg',
    tag: 'DARI TETANGGA, UNTUK KITA',
    title: 'Temukan karya & makanan lokal',
    description:
        'Dari tas rajut sampai camilan favorit, temukan cerita dan kreasi terbaik di sekitarmu.',
  ),
  _OnboardingData(
    illustration: 'assets/illustrations/store_trend.svg',
    tag: 'MULAI DARI KARYAMU',
    title: 'Jual produkmu dengan mudah',
    description:
        'Buka etalase, unggah produk, dan jangkau pelanggan baru. Satu akun untuk belanja dan berjualan.',
  ),
  _OnboardingData(
    illustration: 'assets/illustrations/payment_card.svg',
    tag: 'BELANJA TANPA RIBET',
    title: 'Bayar praktis: QRIS, COD, atau ambil di tempat',
    description:
        'Pilih cara bayar yang paling nyaman. Belanja lokal terasa lebih dekat dan mudah.',
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  bool get _isLast => _index == _pages.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() => context.go(AppRoutes.login);

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 12, 0),
              child: Row(
                children: [
                  const AppLogo(size: 24),
                  const Spacer(),
                  TextButton(
                    onPressed: _finish,
                    child: Text(
                      'Lewati',
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => _OnboardingPage(data: _pages[i]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: _PageDots(count: _pages.length, index: _index),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: PrimaryButton(
                label: 'Lanjut',
                icon: AppIcons.arrowRight,
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data});

  final _OnboardingData data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Center(
              child: SvgPicture.asset(data.illustration, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              data.tag,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.6,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(data.title, style: AppTextStyles.h1),
          const SizedBox(height: 12),
          Text(
            data.description,
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            margin: const EdgeInsets.only(right: 6),
            width: i == index ? 28 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == index ? AppColors.primary : const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
      ],
    );
  }
}