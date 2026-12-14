import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Kotak unggah berbingkai putus-putus (bukti transfer, foto, dll).
class UploadBox extends StatelessWidget {
  const UploadBox({
    super.key,
    required this.label,
    required this.onTap,
    this.uploadedLabel,
    this.icon = AppIcons.imagePlus,
  });

  final String label;
  final VoidCallback onTap;
  final String? uploadedLabel; // kalau terisi, tampil sebagai sudah terunggah
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final done = uploadedLabel != null;
    final color = done ? AppColors.success : AppColors.primary;

    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: _DashedBorderPainter(color.withValues(alpha: 0.5)),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          decoration: BoxDecoration(
            color: done ? AppColors.successSoft : AppColors.primarySoft,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(done ? AppIcons.checkCircle : icon, size: 28, color: color),
              const SizedBox(height: 8),
              Text(
                uploadedLabel ?? label,
                textAlign: TextAlign.center,
                style: AppTextStyles.caption.copyWith(
                  color: done ? AppColors.success : AppColors.primaryDark,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(16)),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 6), paint);
        distance += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) => old.color != color;
}
