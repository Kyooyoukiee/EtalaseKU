/// 85000 -> "Rp85.000"
String formatRupiah(int value) {
  final s = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buffer.write('.');
    buffer.write(s[i]);
  }
  return 'Rp$buffer';
}

/// 4.9 -> "4,9"
String formatRating(double value) => value.toString().replaceAll('.', ',');

/// "081234567890" -> "0812 •••• 7890"
String maskPhone(String phone) {
  final d = phone.replaceAll(RegExp(r'\D'), '');
  if (d.length < 8) return phone;
  return '${d.substring(0, 4)} •••• ${d.substring(d.length - 4)}';
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// 24 Okt
String formatDateShort(DateTime d) => '${d.day} ${_months[d.month - 1]}';

/// 24 Okt 2026
String formatDate(DateTime d) => '${formatDateShort(d)} ${d.year}';

/// 14.30
String formatTime(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}.${d.minute.toString().padLeft(2, '0')}';

const _monthsLong = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// 24 Oktober 2026
String formatDateLong(DateTime d) =>
    '${d.day} ${_monthsLong[d.month - 1]} ${d.year}';

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Label waktu di daftar chat: "14.10", "Kemarin", atau "22 Okt".
String formatChatTime(DateTime t) {
  final now = DateTime.now();
  if (isSameDay(t, now)) return formatTime(t);
  if (isSameDay(t, now.subtract(const Duration(days: 1)))) return 'Kemarin';
  return formatDateShort(t);
}

/// Pemisah tanggal di dalam chat: "Hari ini, 24 Oktober 2026".
String formatDayLabel(DateTime t) {
  final now = DateTime.now();
  if (isSameDay(t, now)) return 'Hari ini, ${formatDateLong(t)}';
  if (isSameDay(t, now.subtract(const Duration(days: 1)))) {
    return 'Kemarin, ${formatDateLong(t)}';
  }
  return formatDateLong(t);
}

/// Nama bulan saja, contoh: "Oktober"
String formatMonth(DateTime d) => _monthsLong[d.month - 1];
