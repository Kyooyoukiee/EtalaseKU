import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/ui.dart';
import '../../data/dummy/dummy_products.dart';
import '../../data/dummy/dummy_stores.dart';
import '../../data/models/store.dart';
import '../../shared/widgets/app_chip.dart';
import '../../shared/widgets/app_tabs.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/icon_action.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/screen_header.dart';
import '../../shared/widgets/sliver_product_grid.dart';
import '../../shared/widgets/status_badge.dart';
import '../chat/chat_controller.dart';
import '../favorites/favorites_controller.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key, required this.storeId});

  final String storeId;

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  static const _tabs = ['Produk', 'Ulasan', 'Tentang'];
  static const _badgeChips = ['Semua', 'Terlaris', 'Pre-Order'];
  static const _sampleReviews = [
    (name: 'Rani Ayu', text: 'Barangnya sesuai foto, penjualnya ramah.'),
    (name: 'Dewi Sari', text: 'Pengemasan rapi dan cepat diproses.'),
    (name: 'Alya Rahma', text: 'Kualitasnya bagus, pasti beli lagi!'),
  ];

  late final Store? _store = storeById(widget.storeId);
  int _tab = 0;
  bool get _following => favoritesController.isFollowing(widget.storeId);
  String _badge = 'Semua';

  @override
  Widget build(BuildContext context) {
    final store = _store;
    if (store == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'Toko'),
              Expanded(
                child: EmptyState(
                  illustration: 'assets/illustrations/empty_search.svg',
                  title: 'Toko tidak ditemukan',
                  message: 'Toko ini mungkin sudah tidak aktif.',
                  actionLabel: 'Kembali ke beranda',
                  onAction: () => context.go(AppRoutes.home),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final all = allProducts().where((p) => p.storeId == store.id).toList();
    final shown = all
        .where((p) => _badge == 'Semua' || p.badge == _badge)
        .toList();
    final distance = store.distanceKm.toString().replaceAll('.', ',');
    final followers = store.followers + (_following ? 1 : 0);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: store.name,
              trailing: IconAction(
                icon: AppIcons.share,
                onTap: () => showComingSoon(context, 'Bagikan toko'),
              ),
            ),
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Banner(
                            headline: store.headline,
                            tagline: store.tagline,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryTint,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Icon(
                                  AppIcons.store,
                                  size: 32,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      store.name,
                                      style: AppTextStyles.h2.copyWith(
                                        fontSize: 24,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '★ ${formatRating(store.rating)} · $followers pengikut · ${store.area}',
                                      style: AppTextStyles.caption.copyWith(
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      store.isOpen
                                          ? 'Buka · ${store.hours} · $distance km'
                                          : 'Sedang libur · belum menerima pesanan baru',
                                      style: AppTextStyles.caption.copyWith(
                                        fontSize: 13,
                                        color: store.isOpen
                                            ? AppColors.success
                                            : AppColors.error,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: PrimaryButton(
                                  label: 'Chat Penjual',
                                  icon: AppIcons.chat,
                                  outlined: true,
                                  onPressed: () => context.push(
                                    AppRoutes.chatRoom(store.id),
                                    extra: const ChatArgs(),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: PrimaryButton(
                                  label: _following ? 'Mengikuti' : '+ Ikuti',
                                  outlined: _following,
                                  onPressed: () => setState(
                                    () => favoritesController.toggleFollow(
                                      widget.storeId,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          AppTabs(
                            labels: _tabs,
                            selected: _tab,
                            onChanged: (i) => setState(() => _tab = i),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_tab == 0) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Koleksi pilihan · ${all.length} produk',
                              style: AppTextStyles.title,
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final b in _badgeChips)
                                  AppChip(
                                    label: b,
                                    selected: _badge == b,
                                    onTap: () => setState(() => _badge = b),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (shown.isEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'Belum ada produk dengan label ini.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        sliver: SliverProductGrid(
                          products: shown,
                          onTap: (p) => context.push(AppRoutes.product(p.id)),
                        ),
                      ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final p in store.payments) StatusBadge(p),
                          ],
                        ),
                      ),
                    ),
                  ] else if (_tab == 1)
                    SliverToBoxAdapter(child: _reviews(store))
                  else
                    SliverToBoxAdapter(child: _about(store)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reviews(Store store) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '★ ${formatRating(store.rating)}',
            style: AppTextStyles.h1.copyWith(fontSize: 36),
          ),
          Text('Rata-rata penilaian pembeli', style: AppTextStyles.caption),
          const SizedBox(height: 16),
          for (final r in _sampleReviews)
            Container(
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
                  Text(
                    r.name,
                    style: AppTextStyles.title.copyWith(fontSize: 15),
                  ),
                  Text('Pembeli terverifikasi', style: AppTextStyles.caption),
                  const SizedBox(height: 8),
                  Text(r.text, style: AppTextStyles.body),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _about(Store store) {
    Widget row(IconData icon, String title, String value) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.label),
                Text(
                  value,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            store.about,
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),
          row(AppIcons.pin, 'Alamat', store.area),
          row(AppIcons.clock, 'Jam buka', 'Senin–Sabtu · ${store.hours}'),
          Text('Metode yang tersedia', style: AppTextStyles.label),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final p in store.payments) StatusBadge(p)],
          ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.headline, required this.tagline});

  final String headline;
  final String tagline;

  @override
  Widget build(BuildContext context) {
    const brown = Color(0xFF8B4F2B);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: double.infinity,
        color: AppColors.primarySoft,
        child: Stack(
          children: [
            Positioned(
              right: -36,
              top: -30,
              child: Container(
                width: 150,
                height: 150,
                decoration: const BoxDecoration(
                  color: AppColors.primaryTint,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    headline,
                    style: AppTextStyles.h1.copyWith(
                      fontSize: 26,
                      color: brown,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tagline,
                    style: AppTextStyles.body.copyWith(color: brown),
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
