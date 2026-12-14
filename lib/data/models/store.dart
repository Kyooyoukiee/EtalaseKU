class Store {
  const Store({
    required this.id,
    required this.name,
    required this.rating,
    required this.area,
    required this.address,
    required this.distanceKm,
    required this.kind,
    required this.followers,
    required this.headline,
    required this.tagline,
    required this.about,
    this.hours = '09.00–17.00',
    this.payments = const ['QRIS', 'Ambil di tempat', 'Antar kurir'],
    this.isOpen = true,
    this.offersPickup = true,
    this.offersCourier = true,
    this.offersCod = true,
    this.acceptsQris = true,
    this.acceptsBank = true,
    this.acceptsEwallet = true,
    this.acceptsCash = true,
  });

  final String id;
  final String name;
  final double rating;
  final String area; // contoh: "Dago, Bandung"
  final String address; // alamat lengkap untuk ambil di tempat
  final double distanceKm;
  final String kind; // contoh: "Karya rajut"
  final int followers;
  final String headline; // tulisan besar di spanduk toko
  final String tagline; // tulisan kecil di spanduk toko
  final String about; // deskripsi di tab Tentang
  final String hours;
  final List<String> payments;

  final bool isOpen; // false = mode libur
  final bool offersPickup;
  final bool offersCourier;
  final bool offersCod;
  final bool acceptsQris;
  final bool acceptsBank;
  final bool acceptsEwallet;
  final bool acceptsCash; // bayar di toko saat ambil
}
