import 'package:flutter/foundation.dart';

/// Data akun yang sedang masuk.
class ProfileController extends ChangeNotifier {
  String name = 'Nadia Putri';
  String email = 'nadia.putri@email.com';
  String phone = '0812 3456 7890';
  String? photoPath; // path foto profil, null = belum ada foto

  String get firstName {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.first.isEmpty ? 'kamu' : parts.first;
  }

  /// Contoh: "Nadia Putri" -> "NP"
  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts[1][0]).toUpperCase();
  }

  void update({String? name, String? email, String? phone, String? photoPath}) {
    if (name != null) this.name = name;
    if (email != null) this.email = email;
    if (phone != null) this.phone = phone;
    if (photoPath != null) this.photoPath = photoPath;
    notifyListeners();
  }
}

final profileController = ProfileController();
