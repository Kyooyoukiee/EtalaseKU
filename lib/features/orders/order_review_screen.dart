import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/ui.dart';
import '../../data/models/order.dart';
import '../../shared/widgets/app_switch.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/bottom_action_bar.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/order_line_tile.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/screen_header.dart';
import '../../shared/widgets/upload_box.dart';
import 'order_controller.dart';
import '../profile/profile_controller.dart';

class OrderReviewScreen extends StatefulWidget {
  const OrderReviewScreen({super.key, required this.number});

  final String number;

  @override
  State<OrderReviewScreen> createState() => _OrderReviewScreenState();
}

class _OrderReviewScreenState extends State<OrderReviewScreen> {
  static const _labels = [
    '',
    'Sangat kecewa',
    'Kurang puas',
    'Cukup',
    'Puas',
    'Sangat puas',
  ];

  late final Order? _order = orderController.byNumber(widget.number);
  final _text = TextEditingController();
  int _rating = 5;
  int _photos = 0;
  bool _showName = true;
  bool _loading = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _addPhoto() {
    if (_photos >= 3) {
      showMessage(context, 'Maksimal 3 foto');
      return;
    }
    // Simulasi: pemilih foto sungguhan dipasang nanti.
    setState(() => _photos++);
  }

  Future<void> _submit() async {
    final o = _order;
    if (o == null) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1)); // simulasi
    if (!mounted) return;
    orderController.markReviewed(o, _rating);
    showMessage(context, 'Terima kasih atas ulasanmu!');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final o = _order;

    if (o == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(
                title: 'Beri Ulasan',
                fallbackRoute: AppRoutes.orders,
              ),
              Expanded(
                child: EmptyState(
                  illustration: 'assets/illustrations/empty_orders.svg',
                  title: 'Pesanan tidak ditemukan',
                  message: 'Ulasan hanya bisa diberikan untuk pesananmu.',
                  actionLabel: 'Ke Pesanan Saya',
                  onAction: () => context.go(AppRoutes.orders),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(
              title: 'Beri Ulasan',
              fallbackRoute: AppRoutes.orders,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${o.storeName} · #${o.number}',
                            style: AppTextStyles.caption,
                          ),
                          const SizedBox(height: 12),
                          OrderLineTile(line: o.lines.first),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    Center(
                      child: Text(
                        'Suka dengan karyanya?',
                        style: AppTextStyles.h1.copyWith(fontSize: 24),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: Text(
                        'Ulasanmu berarti untuk usaha lokal.',
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 1; i <= 5; i++)
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => setState(() => _rating = i),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: AnimatedScale(
                                scale: i <= _rating ? 1 : 0.9,
                                duration: const Duration(milliseconds: 150),
                                child: Icon(
                                  AppIcons.star,
                                  size: 44,
                                  color: i <= _rating
                                      ? AppColors.primary
                                      : const Color(0xFFE5E7EB),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: Text(
                        _labels[_rating],
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    AppTextField(
                      label: 'Ceritakan pengalamanmu',
                      hint: 'Ceritakan kualitas produk dan pelayanan penjual',
                      controller: _text,
                      maxLines: 4,
                    ),
                    const SizedBox(height: 16),
                    UploadBox(
                      label: 'Tambah foto produk · maksimal 3 foto',
                      uploadedLabel: _photos > 0
                          ? '$_photos/3 foto ditambahkan · ketuk untuk menambah'
                          : null,
                      onTap: _addPhoto,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tampilkan nama pada ulasan',
                                style: AppTextStyles.title.copyWith(
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                profileController.name,
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                        AppSwitch(
                          value: _showName,
                          onChanged: (v) => setState(() => _showName = v),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            BottomActionBar(
              child: PrimaryButton(
                label: 'Kirim Ulasan',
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
