import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Gambar peta ilustrasi (bukan peta sungguhan) dengan pin oranye.
class MapPlaceholder extends StatelessWidget {
  const MapPlaceholder({super.key, required this.onTap, this.height = 150});

  final VoidCallback onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(child: CustomPaint(painter: _MapPainter())),
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(AppIcons.pin, size: 26, color: Colors.white),
              ),
              Positioned(
                bottom: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Atur titik lokasi di peta',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFEEF2EA),
    );

    RRect block(double l, double t, double w, double h) =>
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.width * l,
            size.height * t,
            size.width * w,
            size.height * h,
          ),
          const Radius.circular(18),
        );

    canvas.drawRRect(
      block(0.08, 0.12, 0.30, 0.50),
      Paint()..color = const Color(0xFFDCE8CF),
    );
    canvas.drawRRect(
      block(0.62, 0.18, 0.30, 0.45),
      Paint()..color = const Color(0xFFF3E6D6),
    );

    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(0, size.height * 0.72),
      Offset(size.width, size.height * 0.30),
      road,
    );
    canvas.drawLine(
      Offset(size.width * 0.42, 0),
      Offset(size.width * 0.56, size.height),
      road,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
