class Address {
  const Address({
    required this.id,
    required this.label,
    required this.recipient,
    required this.phone,
    required this.street,
    required this.city,
    this.landmark = '',
    this.isPrimary = false,
  });

  final String id;
  final String label; // Rumah, Kantor, dll
  final String recipient;
  final String phone;
  final String street; // jalan, RT/RW, kelurahan, kecamatan
  final String city; // contoh: "Bandung, Jawa Barat · 40135"
  final String landmark;
  final bool isPrimary;

  /// Alamat lengkap dalam satu kalimat, dipakai di checkout dan pesanan.
  String get fullAddress => '$street, ${city.replaceAll(' · ', ' ')}';

  Address copyWith({
    String? label,
    String? recipient,
    String? phone,
    String? street,
    String? city,
    String? landmark,
    bool? isPrimary,
  }) {
    return Address(
      id: id,
      label: label ?? this.label,
      recipient: recipient ?? this.recipient,
      phone: phone ?? this.phone,
      street: street ?? this.street,
      city: city ?? this.city,
      landmark: landmark ?? this.landmark,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }
}
