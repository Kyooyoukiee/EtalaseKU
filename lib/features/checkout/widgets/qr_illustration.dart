import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// QR ilustrasi (BUKAN QR sungguhan), dengan logo EKU di tengah.
class QrIllustration extends StatelessWidget {
  const QrIllustration({super.key, required this.seed, this.size = 220});

  final String
  seed; // dari sini pola acak dibuat, supaya tetap sama per pesanan
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(size: Size.square(size), painter: _QrPainter(seed)),
          Container(
            width: size * 0.2,
            height: size * 0.2,
            decoration: BoxDecoration(
              color: const Color(0xFFF97316),
              borderRadius: BorderRadius.circular(size * 0.05),
              border: Border.all(color: Colors.white, width: 4),
            ),
            child: Center(
              child: Text(
                'EKU',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: size * 0.06,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.seed);

  final String seed;
  static const _n = 25;
  static const _dark = Color(0xFF1F2937);

  @override
  void paint(Canvas canvas, Size size) {
    final m = size.width / _n;
    final dark = Paint()..color = _dark;
    final light = Paint()..color = Colors.white;
    final rnd = Random(seed.hashCode);

    bool inFinder(int r, int c) =>
        (r < 8 && c < 8) || (r < 8 && c >= _n - 8) || (r >= _n - 8 && c < 8);
    bool inCenter(int r, int c) => (r - 12).abs() <= 3 && (c - 12).abs() <= 3;

    for (var r = 0; r < _n; r++) {
      for (var c = 0; c < _n; c++) {
        if (inFinder(r, c) || inCenter(r, c)) continue;
        if (rnd.nextDouble() < 0.5) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(c * m, r * m, m, m).deflate(m * 0.04),
              Radius.circular(m * 0.2),
            ),
            dark,
          );
        }
      }
    }

    void finder(int r, int c) {
      RRect box(int offset, int cells) => RRect.fromRectAndRadius(
        Rect.fromLTWH((c + offset) * m, (r + offset) * m, cells * m, cells * m),
        Radius.circular(m * 0.9),
      );
      canvas.drawRRect(box(0, 7), dark);
      canvas.drawRRect(box(1, 5), light);
      canvas.drawRRect(box(2, 3), dark);
    }

    finder(0, 0);
    finder(0, _n - 7);
    finder(_n - 7, 0);
  }

  @override
  bool shouldRepaint(covariant _QrPainter old) => old.seed != seed;
}
