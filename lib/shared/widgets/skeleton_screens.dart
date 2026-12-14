import 'package:material_ui/material_ui.dart';

import 'skeleton.dart';

/// Dua kartu produk berdampingan.
class _ProductRowSkeleton extends StatelessWidget {
  const _ProductRowSkeleton();

  Widget _card() => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AspectRatio(
        aspectRatio: 1,
        child: SkeletonBox(width: double.infinity, radius: 22),
      ),
      SizedBox(height: 10),
      SkeletonBox(width: 120, height: 14),
      SizedBox(height: 8),
      SkeletonBox(width: 80, height: 16),
      SizedBox(height: 8),
      SkeletonBox(width: 100, height: 10),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _card()),
        const SizedBox(width: 16),
        Expanded(child: _card()),
      ],
    );
  }
}

class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Shimmer(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 110, height: 14),
                      SizedBox(height: 8),
                      SkeletonBox(width: 180, height: 28),
                    ],
                  ),
                  Spacer(),
                  SkeletonBox(width: 36, height: 36, circle: true),
                  SizedBox(width: 12),
                  SkeletonBox(width: 36, height: 36, circle: true),
                ],
              ),
              const SizedBox(height: 16),
              const SkeletonBox(width: double.infinity, height: 52, radius: 16),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < 5; i++)
                    const Column(
                      children: [
                        SkeletonBox(width: 56, height: 56, radius: 18),
                        SizedBox(height: 8),
                        SkeletonBox(width: 40, height: 10),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const SkeletonBox(
                width: double.infinity,
                height: 120,
                radius: 24,
              ),
              const SizedBox(height: 24),
              const SkeletonBox(width: 150, height: 22),
              const SizedBox(height: 14),
              const _ProductRowSkeleton(),
              const SizedBox(height: 20),
              const _ProductRowSkeleton(),
            ],
          ),
        ),
      ),
    );
  }
}

class ExploreSkeleton extends StatelessWidget {
  const ExploreSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Shimmer(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  SkeletonBox(width: 140, height: 30),
                  Spacer(),
                  SkeletonBox(width: 36, height: 36, circle: true),
                ],
              ),
              const SizedBox(height: 12),
              const Row(
                children: [
                  Expanded(child: SkeletonBox(height: 52, radius: 16)),
                  SizedBox(width: 12),
                  SkeletonBox(width: 52, height: 52, radius: 16),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  for (var i = 0; i < 4; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    const SkeletonBox(width: 68, height: 36, radius: 18),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              const SkeletonBox(width: 140, height: 14),
              const SizedBox(height: 12),
              const _ProductRowSkeleton(),
              const SizedBox(height: 20),
              const _ProductRowSkeleton(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Untuk layar berisi daftar kartu (Pesanan Saya).
class ListSkeleton extends StatelessWidget {
  const ListSkeleton({super.key});

  Widget _card() => const Padding(
    padding: EdgeInsets.only(bottom: 16),
    child: SkeletonBox(width: double.infinity, height: 190, radius: 22),
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Shimmer(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonBox(width: 180, height: 30),
              const SizedBox(height: 16),
              const Row(
                children: [
                  SkeletonBox(width: 80, height: 16),
                  SizedBox(width: 24),
                  SkeletonBox(width: 70, height: 16),
                  SizedBox(width: 24),
                  SkeletonBox(width: 100, height: 16),
                ],
              ),
              const SizedBox(height: 24),
              _card(),
              _card(),
              _card(),
            ],
          ),
        ),
      ),
    );
  }
}
