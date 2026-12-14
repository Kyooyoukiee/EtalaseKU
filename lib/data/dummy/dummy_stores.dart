import '../models/store.dart';
import '../../features/seller/seller_controller.dart';

const dummyStores = <Store>[
  Store(
    id: 's1',
    name: 'Laras Craft',
    rating: 4.9,
    area: 'Dago, Bandung',
    address: 'Jl. Dago No. 28, Bandung',
    distanceKm: 1.2,
    kind: 'Karya rajut',
    followers: 128,
    headline: 'Dirajut dengan hati.',
    tagline: 'Karya kecil, cerita yang hangat.',
    about: 'Studio rajut kecil di Dago yang membuat tas dan aksesori dari benang katun, dikerjakan satu per satu.',
  ),
  Store(
    id: 's2',
    name: 'Dapur Rasa',
    rating: 4.8,
    area: 'Coblong, Bandung',
    address: 'Jl. Cihampelas No. 15, Bandung',
    distanceKm: 0.8,
    kind: 'Camilan rumahan',
    followers: 96,
    headline: 'Dimasak dengan rasa.',
    tagline: 'Camilan rumahan, hangat seperti buatan sendiri.',
    about: 'Dapur rumahan yang menyajikan brownies dan camilan segar setiap hari, dibuat setelah pesanan masuk.',
  ),
  Store(
    id: 's3',
    name: 'Kopi Kita',
    rating: 4.9,
    area: 'Dago, Bandung',
    address: 'Jl. Ir. H. Juanda No. 60, Bandung',
    distanceKm: 1.5,
    kind: 'Kopi & minuman',
    followers: 214,
    headline: 'Ngopi bareng tetangga.',
    tagline: 'Kopi lokal, racikan yang akrab.',
    about:
        'Kedai kopi kecil dengan biji pilihan petani lokal dan gula aren asli.',
  ),
  Store(
    id: 's4',
    name: 'Ruang Pakai',
    rating: 4.8,
    area: 'Lebakgede, Bandung',
    address: 'Jl. Cisitu Lama No. 9, Bandung',
    distanceKm: 2.1,
    kind: 'Fashion',
    followers: 87,
    headline: 'Pakaian untuk hari-harimu.',
    tagline: 'Fashion katun yang nyaman dan sederhana.',
    about: 'Label fashion lokal dengan potongan sederhana dan bahan katun yang adem dipakai.',
  ),
  Store(
    id: 's5',
    name: 'Nadia Studio',
    rating: 4.9,
    area: 'Dago, Bandung',
    address: 'Jl. Melati No. 12, Dago, Bandung',
    distanceKm: 0.3,
    kind: 'Karya rajut',
    followers: 42,
    headline: 'Dirajut dengan hati.',
    tagline: 'Karya rajut handmade untuk menemani hari-hari hangatmu.',
    about: 'Karya rajut handmade untuk menemani hari-hari hangatmu. Dibuat dengan hati di Bandung.',
  ),
];

Store? storeById(String id) {
  if (sellerController.ownsStore(id)) return sellerController.toStore();
  return dummyStores.where((s) => s.id == id).firstOrNull;
}
