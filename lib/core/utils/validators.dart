/// Aturan cek isian form. Mengembalikan teks error, atau null kalau sudah benar.
class Validators {
  Validators._();

  static final _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
  static final _phoneRegex = RegExp(r'^(\+62|62|0)8[0-9]{8,12}$');

  static String? name(String v) =>
      v.trim().isEmpty ? 'Nama wajib diisi' : null;

  static String? email(String v) {
    final s = v.trim();
    if (s.isEmpty) return 'Email wajib diisi';
    return _emailRegex.hasMatch(s) ? null : 'Email tidak valid';
  }

  static String? phone(String v) {
    final s = v.replaceAll(RegExp(r'[\s-]'), '');
    if (s.isEmpty) return 'Nomor WhatsApp wajib diisi';
    return _phoneRegex.hasMatch(s) ? null : 'Nomor WhatsApp tidak valid';
  }

  /// Untuk kolom login yang menerima email ATAU nomor WhatsApp.
  static String? emailOrPhone(String v) {
    final s = v.trim();
    if (s.isEmpty) return 'Email atau nomor WhatsApp wajib diisi';
    if (s.contains('@')) return email(s);
    if (RegExp(r'^[0-9+\s-]+$').hasMatch(s)) return phone(s);
    return 'Email tidak valid';
  }

  static String? password(String v) =>
      v.length < 8 ? 'Password minimal 8 karakter' : null;

  static String? confirmPassword(String v, String original) =>
      v != original ? 'Password tidak sama' : null;
}