import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Teks hitung mundur (mm:ss, atau hh:mm:ss kalau [showHours]).
class CountdownText extends StatefulWidget {
  const CountdownText({
    super.key,
    required this.duration,
    this.showHours = false,
    this.style,
    this.onExpired,
  });

  final Duration duration;
  final bool showHours;
  final TextStyle? style;
  final VoidCallback? onExpired;

  @override
  State<CountdownText> createState() => _CountdownTextState();
}

class _CountdownTextState extends State<CountdownText> {
  late int _left = widget.duration.inSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _left--);
      if (_left <= 0) {
        t.cancel();
        widget.onExpired?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _two(int v) => v.toString().padLeft(2, '0');

  String get _text {
    final s = _left < 0 ? 0 : _left;
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    final sec = s % 60;
    return widget.showHours
        ? '${_two(h)}:${_two(m)}:${_two(sec)}'
        : '${_two(s ~/ 60)}:${_two(sec)}';
  }

  @override
  Widget build(BuildContext context) => Text(_text, style: widget.style);
}
